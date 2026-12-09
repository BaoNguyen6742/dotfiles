# /// script
# requires-python = ">=3.10"
# dependencies = ["minio==7.2.20", "tqdm>=4.67,<5", "urllib3>=2,<3"]
# ///
"""MinIO CLI for the /minio-api reverse proxy used by download.py."""

import argparse
import json
import os
import re
import ssl
import sys
import tempfile
from itertools import islice
from pathlib import Path
from urllib.parse import urlsplit, urlunsplit

from minio import Minio
from minio.error import S3Error
from tqdm import tqdm
from urllib3 import PoolManager, Timeout

KEY_FILE = Path.home() / "Documents/Keys/Minio/key.json"
API_PREFIX = "/minio-api"


class CliError(Exception):
    """An error whose message is safe to display."""


class ProxyPool(PoolManager):
    def __init__(self, host):
        super().__init__(ssl_context=ssl.create_default_context(),
                         timeout=Timeout(connect=10, read=60), maxsize=8)
        self.host = host

    def urlopen(self, method, url, *args, **kwargs):
        parts = urlsplit(url)
        if parts.scheme != "https" or parts.netloc.casefold() != self.host.casefold():
            raise CliError("Refusing to send a signed request outside the configured HTTPS host.")
        # MinIO signs the original S3 path. The proxy strips this prefix.
        routed = urlunsplit((parts.scheme, parts.netloc, API_PREFIX + (parts.path or "/"),
                             parts.query, ""))
        kwargs["redirect"] = False
        return super().urlopen(method, routed, *args, **kwargs)


def make_client():
    try:
        config = json.loads(KEY_FILE.read_text(encoding="utf-8"))
        url, access, secret = (config[k] for k in ("url", "accessKey", "secretKey"))
        if not all(isinstance(v, str) and v.strip() for v in (url, access, secret)):
            raise ValueError
        parts = urlsplit(url)
        if (parts.scheme != "https" or not parts.hostname or parts.username is not None
                or parts.password is not None or parts.query or parts.fragment):
            raise ValueError
        endpoint = parts.netloc
        return Minio(endpoint, access_key=access, secret_key=secret, secure=True,
                     http_client=ProxyPool(endpoint))
    except OSError:
        raise CliError("Cannot read ~/Documents/Keys/Minio/key.json or initialize TLS.") from None
    except (TypeError, ValueError, KeyError):
        raise CliError("key.json must contain an HTTPS url, accessKey, and secretKey.") from None


def emit(**record):
    print(json.dumps(record, default=str))


def download(client, bucket, key, destination, overwrite):
    destination = destination.expanduser()
    if not destination.parent.is_dir():
        raise CliError("Destination parent directory does not exist.")
    if not overwrite and os.path.lexists(destination):
        raise CliError("Destination exists. Choose another path or explicitly use --overwrite.")
    tmp_path = None
    try:
        with tempfile.NamedTemporaryFile(dir=destination.parent, prefix=".minio-",
                                         suffix=".part", delete=False) as target:
            tmp_path = Path(target.name)
            response = client.get_object(bucket, key)
            try:
                with tqdm(
                    total=response.length_remaining,
                    desc="Downloading",
                    unit="B",
                    unit_scale=True,
                    unit_divisor=1024,
                    file=sys.stderr,
                    disable=None,
                ) as progress:
                    for chunk in response.stream(amt=1024 * 1024, decode_content=False):
                        target.write(chunk)
                        progress.update(len(chunk))
            finally:
                try:
                    response.close()
                finally:
                    response.release_conn()
        size = tmp_path.stat().st_size
        if overwrite:
            os.replace(tmp_path, destination)
        else:
            # Linking in the same directory atomically publishes without clobbering.
            try:
                os.link(tmp_path, destination)
            except FileExistsError:
                raise CliError("Destination exists; no file was replaced.") from None
        emit(path=str(destination.absolute()), size=size)
    finally:
        if tmp_path is not None:
            tmp_path.unlink(missing_ok=True)


def run(args, client):
    if args.command == "buckets":
        for bucket in client.list_buckets():
            emit(bucket=bucket.name, created=bucket.creation_date)
    elif args.command == "ls":
        objects = client.list_objects(args.bucket, prefix=args.prefix, recursive=args.recursive)
        for obj in islice(objects, args.limit):
            emit(key=obj.object_name, size=obj.size, modified=obj.last_modified, prefix=obj.is_dir)
    elif args.command == "stat":
        obj = client.stat_object(args.bucket, args.key)
        emit(bucket=args.bucket, key=obj.object_name, size=obj.size,
             modified=obj.last_modified, etag=obj.etag)
    elif args.command == "download":
        download(client, args.bucket, args.key, args.destination, args.overwrite)
    elif args.command == "upload":
        source = args.source.expanduser()
        if not source.is_file():
            raise CliError("Upload source must be a local regular file.")
        obj = client.fput_object(args.bucket, args.key, str(source))
        emit(bucket=args.bucket, key=args.key, etag=obj.etag, version_id=obj.version_id)


def positive_int(value):
    number = int(value)
    if number < 1 or number > sys.maxsize:
        raise argparse.ArgumentTypeError("expected a positive integer")
    return number


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("buckets", help="list accessible buckets")
    listing = commands.add_parser("ls", help="list keys or common prefixes")
    listing.add_argument("bucket")
    listing.add_argument("--prefix", default="")
    listing.add_argument("--recursive", action="store_true")
    listing.add_argument("--limit", type=positive_int, default=25)
    for operation in ("stat", "download", "upload"):
        command = commands.add_parser(operation)
        command.add_argument("bucket")
        command.add_argument("key")
        if operation == "download":
            command.add_argument("destination", type=Path)
            command.add_argument("--overwrite", action="store_true", help="replace local file")
        if operation == "upload":
            command.add_argument("source", type=Path)
            command.add_argument("--allow-replace", action="store_true", required=True,
                                 help="acknowledge that this can replace the remote object")
    args = parser.parse_args()
    try:
        run(args, make_client())
    except CliError as exc:
        print(f"MinIO: {exc}", file=sys.stderr)
        return 1
    except S3Error as exc:
        code = exc.code if re.fullmatch(r"[A-Za-z][A-Za-z0-9_]{0,63}", exc.code or "") else "UnknownError"
        print(f"MinIO {args.command}: S3 error {code}", file=sys.stderr)
        return 1
    except Exception as exc:
        # SDK and transport exceptions can contain request details or response bodies.
        print(f"MinIO {args.command}: {type(exc).__name__}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())

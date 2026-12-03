---
name: file-structure
description: How to organise files and folders in the user's projects, for both code and run outputs. Use this whenever you create, move or rename a file or folder, add a module or package, set up or restructure a project, split a folder that is growing, run a script or command that writes output files, write code that saves results, when the user asks to run something again or compare runs, or when you tell the user where a file or folder is. Use it even when adding a single file.
---

# File structure

A person should be able to find a file by browsing folders, the way they think about the work. A folder with a pile of files fails that. These rules apply to code, tests, docs and outputs, and at every level of folders.

## Principles

1. **Look before you create.** Check the current tree (and `docs/agent/architecture.md` if it exists) before adding any file. If you are adding more than a few files, write the planned tree in your reply.
2. **Group by purpose, not by file type.** Group by what a person is looking for: an area of work in code, an input item in outputs. A folder holding everything of one type is a dump.
3. **Keep splitting inside each folder.** Apply the same rules again inside every folder. Do not stop after one level. A folder is finished when it has few files, or when its files do not fall into groups.
4. **A shared prefix in names is a missing folder.** `user_loader.py`, `user_saver.py` and `user_schema.py` belong in `user/` as `loader.py`, `saver.py` and `schema.py`. The same goes for `sample-01_model-a_result.txt`.
5. **No folder holds more than about 10 files.** The limit is on files. A folder can hold as many sub-folders as there are groups. When a folder passes the limit, split it.
6. **Do not over-split.** A folder with 5 files or fewer usually stays as it is. Do not make a folder for a single file unless it is clearly going to grow. Do not go deeper than about 4 levels.
7. **Names do not repeat the folder.** Inside `loading/`, call the file `image_file.py`, not `loading_image_file.py`. Use the `naming` skill for word choice.
8. **No dumping grounds.** No `utils`, `helpers`, `common`, `misc`, `other` or `extra`. Find what the code is for and name it after that.
9. **Check afterwards.** Look at the tree once more. Any folder with more than about 10 files, or with files sharing a prefix, gets split now, not later.

## Deciding how to split

When a folder has grown, ask what its files do, then group by one of these:

- **Subject**: the same thing they work on (`user`, `order`, `model`).
- **Role or stage**: what part of the process they are (`loading`, `transforms`, `validation`, `schemas`, `routes`).
- **Change together**: files that you would edit in the same change.

Name each sub-folder after the group.

Before, one folder holds everything:

```
src/inference_api/preprocessing/
  __init__.py
  resize_image.py
  normalize_image.py
  crop_image.py
  read_image_file.py
  read_image_url.py
  read_video_frame.py
  check_image_size.py
  check_image_format.py
  build_batch.py
  split_batch.py
```

After, split by role, and the names no longer repeat the folder:

```
src/inference_api/preprocessing/
  __init__.py
  loading/
    __init__.py
    image_file.py
    image_url.py
    video_frame.py
  transforms/
    __init__.py
    resize.py
    normalize.py
    crop.py
  validation/
    __init__.py
    image_size.py
    image_format.py
  batching/
    __init__.py
    build_batch.py
    split_batch.py
```

If a sub-folder grows past the limit later, split it again the same way.

## Code

- One package per area of work, one module per specific piece of it. Packages get an `__init__.py`. Use a `src/` layout unless the project already does something else.
- The top level of the project package holds only the entry point and `__init__.py`. Everything else lives in a package named for its area.
- For a new file, in this order:
  1. An existing package covers this area: put it there, in the right sub-folder.
  2. No package covers it but it is a new area of work: create a package.
  3. You are not sure: ask the user and propose a location.
- If the new location is not in `docs/agent/architecture.md`, tell the user and update the document.
- Split a module when it does more than one job, or when it passes roughly 300 lines.
- Tests mirror the packages, with the same sub-folders (see the `testing` skill).

Good top level:

```
my_project/
  pyproject.toml
  src/inference_api/
    __init__.py
    main.py              entry point only
    config/
    models/
    preprocessing/       split further as shown above
    api/
  tests/
  docs/
  scripts/
  configs/
  data/
  outputs/
```

Bad: everything in one folder.

```
src/inference_api/
  main.py
  model_loader.py
  model_runner.py
  routes.py
  request_schemas.py
  settings.py
  utils.py
```

## Telling the user where a file is

The user reads your reply in a terminal, where relative paths and markdown links are not clickable.

- Write the full absolute path as plain text, like `C:\Users\name\project\outputs\evaluation\2026-11-18_135552\overall\report.md`.
- Do not write a relative path like `./outputs/...`, and do not wrap the path in a markdown link like `[report](outputs/report.md)`.
- Put each path on its own line, with no punctuation touching it, so it can be selected or clicked.
- Use the path style of the user's system (backslashes on Windows).

## Other folders

| Thing                           | Location                          |
| ------------------------------- | --------------------------------- |
| Tests                           | `tests/`, mirroring the packages  |
| Decisions and plans             | `docs/agent/`                     |
| Scripts used across the project | `scripts/`                        |
| Config files                    | `configs/`                        |
| Input data                      | `data/`                           |
| Results of runs                 | `outputs/`, see Run outputs below |

## Run outputs

Each run gets its own folder. Inside it, files are grouped by the same principles.

### Run folders

```
outputs/<kind>/<run_id>/
```

- `<kind>` is the type of run, in plain words: `evaluation`, `benchmark`, `preprocessing`. Same kind of run, same `kind` folder.
- `<run_id>` is the date and time so folders sort in order: `2026-11-16_143012`. If the user says what is different about the run, add a short label: `2026-11-16_143012_lr-0.01`.
- Never write into a folder from an earlier run. Never overwrite.
- Use the same layout and file names in every run of the same kind, so runs can be compared.

### Inside a run folder

Plan the layout before writing any code that saves files. If it is more than a few files, write the planned tree in your reply so the user can see it.

1. **Group by the thing a person asks about.** Usually that is the input item: a document, an image, a test case. Make one folder per item. When the run compares variants (models, settings), make a folder per variant inside the item folder, so the variants sit side by side. Put all the item folders inside one `results/` folder in the run folder, never directly at the top level.
2. **Results where people look.** Final results (the files someone opens) go in the item or variant folder.
3. **Files that describe the whole run** (a comparison report, a metrics file, a results table) go together in an `overall/` folder, next to the `results/` folder. Do not leave them loose at the top of the run folder, and do not put them inside an item folder.
4. **Readable names.** No hashes or random ids. Name by what it is and its order: `image_01.png`, `result.txt`. If a hash is needed to link back to a source, record it in a small `index.json`.
5. **A run folder holds only `overall/`, `results/` and `code/`,** plus `error.txt` when something fails (see below). A script written just for this run goes in `code/`, never loose among the results. A script that many runs use belongs in the project's `scripts/` folder, not in the run folder.
6. **Do not create `run_info.json`.** Do not write any file that records the run's settings, command or environment. The label in the folder name is enough.

### When something fails

The user wants to see the result and the error together, in the same place.

- If an item fails, write `error.txt` in that item's folder (or the variant's folder), right next to whatever result exists, including a partial one. Keep the partial result, do not delete it.
- `error.txt` says what was being processed, the error message, and the traceback.
- Keep going with the other items unless the failure makes the rest pointless. At the end, tell the user which items failed.
- If the whole run fails before it reaches any item, write `error.txt` at the top of the run folder.
- Items that worked get no error file. No `error.txt` means it worked.

### Example

Bad: grouped by file type, prefixes in the names, scripts mixed in.

```
<run_id>/
  process.py
  texts/        sample-01_model-a_result.txt ... 30 files
  images/       19 files with hash names
```

Good: grouped by item, then by variant, and a failure sits next to its result.

```
<run_id>/
  overall/
    report.md
    metrics.json
    comparison.csv
  code/
    compare_documents.py
  results/
    sample-01/
      model-a/
        result.txt
        document.docx
        image_01.png
      model-b/
        result.txt
        document.docx
    sample-02/
      model-a/
        result.txt
      model-b/
        result.txt        partial result, kept
        error.txt
```

### Starting a run

1. Find the `kind`. If it is not clear, ask once.
2. Look inside `outputs/<kind>/`. If there are loose files sitting directly in it, they are output of an earlier run. Move them into a run folder before doing anything else:
   - Name the folder from the files' last modified time.
   - Group them with the rules above if the file names make the grouping obvious. Otherwise leave them as they are and say so.
   - Tell the user what you moved.
   - Never delete or overwrite. If the folder holds a mix of unrelated files, ask first.
3. Create a new run folder and write the new output there.
4. When the user says "run it again" or "run it with X", do this without asking where the output goes.

### In code

Build paths in one place and pass the folder down. Do not assemble output paths by hand in several places, that is how files end up dumped together. If the project already has helpers for this, use them. If not, add them in the package that fits:

```python
import traceback
from datetime import datetime
from pathlib import Path


def make_run_folder(kind: str, label: str = "", root: Path = Path("outputs")) -> Path:
    run_id = datetime.now().strftime("%Y-%m-%d_%H%M%S")
    if label:
        run_id += f"_{label}"
    run_folder = root / kind / run_id
    run_folder.mkdir(parents=True, exist_ok=False)
    return run_folder


def make_item_folder(run_folder: Path, item: str, variant: str = "") -> Path:
    item_folder = run_folder / "results" / item
    if variant:
        item_folder = item_folder / variant
    item_folder.mkdir(parents=True, exist_ok=True)
    return item_folder


def write_error(folder: Path, what: str, error: Exception) -> None:
    details = "".join(traceback.format_exception(type(error), error, error.__traceback__))
    (folder / "error.txt").write_text(f"{what}\n\n{details}", encoding="utf-8")
```

Wrap the work for one item in try/except, call `write_error` with that item's folder, and move on to the next item.

If a script writes to a hard-coded path, change it to take the run folder as an argument and tell the user.

### Notes

- Do not use symlinks such as a `latest` link. The user is on Windows, where they cause trouble.
- Add `outputs/` to `.gitignore` if it is not there yet, and tell the user.
- Before moving or adding files that are not going to be commited like models weight or images or large text file, ..., add those files or folder into gitignore before execute the task.

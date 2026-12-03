# Pi configuration

The Stow package at `packages/pi/` contains the portable part of the global Pi configuration:

- `.pi/agent/settings.json` — preferences and package declarations
- `.pi/agent/extensions/` — user-authored extension source

Runtime data is intentionally not tracked. Authenticate separately on each machine; never copy `auth.json`, sessions, caches, installed packages, or checkpoints into this repository. The separate [`agents` package](packages.md#agents) manages `~/.agents/`, including shared skills.

## Arch Linux and WSL

From the repository root, preview and install the package:

```bash
./scripts/stow.sh --simulate --verbose pi
./scripts/stow.sh --verbose pi
```

The wrapper links `~/.pi/agent/settings.json` and, when the destination is free, the entire `~/.pi/agent/extensions` directory. It keeps `~/.pi` and `~/.pi/agent` as normal local directories, so credentials and runtime state stay outside the repository.

If `extensions` is already a regular directory, Stow leaves it in place and links individual files. To switch an older install to a directory link, check for local-only extensions, then back up the directory and preview the new link (run in Bash):

```bash
backup=$(mktemp -d "$HOME/.pi/agent/extensions.backup.XXXXXX")
mv -T -- "$HOME/.pi/agent/extensions" "$backup"
./scripts/stow.sh --simulate --verbose pi
```

If the preview is clean, run `./scripts/stow.sh --verbose pi`. Keep the backup for any local-only extensions; copy them into the linked directory only if you want them in your checkout. Use `--no-folding` on a fresh install or restow if you prefer individual links.

## Windows PowerShell

From the repository root, run:

```powershell
.\scripts\pi\install.ps1 -DryRun
.\scripts\pi\install.ps1
```

If script execution is blocked for the current process, run:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
```

The Windows installer copies the tracked files from `packages/pi/.pi/agent` into `${PI_CODING_AGENT_DIR}` or `$HOME/.pi/agent`, and backs up changed destination files before replacing them.

After installation, start Pi. It will install missing packages declared in `settings.json`. Sign in with `/login` on each machine. Restart Pi after later settings updates; `/reload` is enough when only extension source changed.

## Updating

On Linux and WSL, extension additions, edits, and removals are visible immediately through the directory link. Run `/reload` in Pi to pick them up. If you use individual file links and a pull adds or removes extensions, preview and refresh the links:

```bash
./scripts/stow.sh --simulate --verbose --restow pi
./scripts/stow.sh --verbose --restow pi
```

On Windows, rerun `scripts/pi/install.ps1` after pulling.

Pi may add machine-local fields such as `lastChangelogVersion` to a copied Windows settings file; those fields are intentionally omitted here. The Windows installer does not delete unrelated extensions. If a tracked extension is removed or renamed, manually remove its old copied version on Windows.

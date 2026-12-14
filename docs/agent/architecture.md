# System config installer architecture

## Layout

```text
scripts/
  install-system.sh  Preview, install/update, or uninstall a system config.
  system/
    paths.sh         Check destination paths and fingerprint installed files.
    changes.sh       Stage file replacements and restore the old files on failure.
    sddm-theme.sh    Select the installed Qt greeter and prepare its theme copy.
system-packages/
  sddm/              Existing SDDM config and theme sources.
docs/
  sddm.md            Fresh install instructions.
tests/
  system/            Isolated tests for the installer lifecycle.
```

## Interactions

- The shell script initially accepts only `sddm`. It maps the existing repository payload to a dedicated local SDDM drop-in and the custom theme under `/usr/local`. Explicit overrides let a machine use different destinations. A separate test-root option redirects system writes without changing paths in the generated config.
- Preview and install select the Qt version before making changes. Check for the upstream SDDM executable for each version (`sddm-greeter-qt6` or `sddm-greeter`) and the corresponding effects module's `qmldir` in the standard Qt QML layouts used by Arch, Fedora, and Debian-family systems. Probe under `--root` for isolated tests. Do not run the greeter, load QML, or query packages during detection. Report the matched paths or the missing prerequisites. Auto tries Qt 6 first; an explicit version never falls back. Uninstall skips detection.
- Preview uses the same destination and conflict checks as installation, without creating files or requiring root. Live install and uninstall require root. No action calls a package manager or restarts the display manager.
- The drop-in leaves the site's main SDDM config alone. If higher-priority settings would override the managed theme or other managed values, the installer reports the conflict before writing. It refuses symlinks as install targets.
- Installation copies the shared theme to its staging directory, writes the selected `QtVersion` into the copied metadata, and for Qt 6 replaces the Qt 5 effects import with `Qt5Compat.GraphicalEffects`. The source theme and installed theme name do not change. Switching versions uses the existing update and rollback flow.
- Installation stages copies before replacing managed files. A root-only record under `/var/lib/dotfiles/sddm` tracks installed files and any explicitly authorized config backup. Updates and uninstall refuse to overwrite or delete unmanaged files or files changed outside the installer. Uninstall restores the original config if one was saved.
- Keep this specific to SDDM rather than adding a general package format. Another system config can get its own mapping once one is needed.

## Test plan

- Exercise preview, fresh install, repeated install, update, and uninstall in isolated roots, including restoring a pre-existing config.
- Verify that a conflicting config, an existing Stow symlink, or an externally edited installed file is reported without modifying that destination.
- In isolated roots with greeter and QML module fixtures, verify Qt 6 preference, Qt 5 fallback, the forced version, failure before writes, and uninstall after dependencies disappear. Check the generated theme for matching imports and `QtVersion`; fixture tests do not establish live rendering.

## Implementation tasks

1. Add Qt selection and staged theme generation; test both variants in isolated roots.
2. Update the fresh-install guide to explain the selected version, overrides, and the separate greeter preview.

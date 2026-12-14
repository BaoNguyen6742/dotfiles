# System config installer architecture

## Layout

```text
scripts/
  install-system.sh  Preview, install/update, or uninstall a system config.
  system/
    paths.sh         Check destination paths and fingerprint installed files.
    changes.sh       Stage file replacements and restore the old files on failure.
system-packages/
  sddm/              Existing SDDM config and theme sources.
docs/
  sddm.md            Fresh install instructions.
tests/
  system/            Isolated tests for the installer lifecycle.
```

## Interactions

- The shell script initially accepts only `sddm`. It maps the existing repository payload to a dedicated local SDDM drop-in and the custom theme under `/usr/local`. Explicit overrides let a machine use different destinations. A separate test-root option redirects system writes without changing paths in the generated config.
- Preview uses the same destination and conflict checks as installation, without creating files or requiring root. Live install and uninstall require root. No action calls a package manager or restarts the display manager.
- The drop-in leaves the site's main SDDM config alone. If higher-priority settings would override the managed theme or other managed values, the installer reports the conflict before writing. It refuses symlinks as install targets.
- Installation stages copies before replacing managed files. A root-only record under `/var/lib/dotfiles/sddm` tracks installed files and any explicitly authorized config backup. Updates and uninstall refuse to overwrite or delete unmanaged files or files changed outside the installer. Uninstall restores the original config if one was saved.
- Keep this specific to SDDM rather than adding a general package format. Another system config can get its own mapping once one is needed.

## Test plan

- Exercise preview, fresh install, repeated install, update, and uninstall in isolated roots, including restoring a pre-existing config.
- Verify that a conflicting config, an existing Stow symlink, or an externally edited installed file is reported without modifying that destination.

## Implementation tasks

1. Add the shell installer and validate the lifecycle in isolated roots.
2. Update the SDDM guide and README for fresh installs.

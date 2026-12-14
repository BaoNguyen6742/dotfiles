# Install the SDDM configuration

These steps work on Linux without relying on a particular package manager. The installer copies root-owned files into the system; SDDM does not read the Git checkout at boot.

## 1. Check the greeter

Install SDDM and its QML dependencies using the tools for your distribution. The installer itself needs Bash, standard Linux file utilities, and `flock` from util-linux. The theme uses `JetBrainsMono Nerd Font`.

The bundled Sugar Candy theme imports `QtGraphicalEffects`, the Qt 5 module. A Qt 6-only greeter may not load it; installing Qt 6's `Qt5Compat.GraphicalEffects` does not provide the same import. Test with the greeter binary your SDDM installation uses before selecting the theme. From the repository root, for example:

```bash
theme="$PWD/system-packages/sddm/usr/local/share/sddm/themes/sugar-candy-dotfiles"
sddm-greeter --test-mode --theme "$theme"
```

The greeter binary name can vary by distribution. If the custom theme fails to render or the greeter falls back to its default theme, stop before installing.

## 2. Preview the destination paths

```bash
./scripts/install-system.sh preview sddm
```

By default, the installer writes the config drop-in here:

/etc/sddm.conf.d/90-dotfiles.conf

And copies the theme here:

/usr/local/share/sddm/themes/sugar-candy-dotfiles/

The main `/etc/sddm.conf` and distro-owned themes are left alone. If a higher-priority config overrides the new settings, the preview reports the file and setting. Resolve the conflict before continuing. On a machine with a different layout, pass the same `--config PATH` and/or `--theme-dir PATH` options to both preview and install. `--theme-dir` is the parent directory for the theme.

## 3. Install and apply

```bash
sudo ./scripts/install-system.sh install sddm
```

The installer does not restart the display manager. Save your work and reboot when you’re ready to use the new theme. To apply later changes from the repository, preview and rerun the same install command.

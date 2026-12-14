# Install the SDDM configuration

These steps work on Linux without relying on a particular package manager. The installer copies root-owned files into the system; SDDM does not read the Git checkout at boot.

## 1. Preview the install

Install SDDM and its QML dependencies using the tools for your distribution. The installer needs Bash, standard Linux file utilities, and `flock` from util-linux. The theme uses `JetBrainsMono Nerd Font`.

From the repository root, preview without `sudo`:

```bash
./scripts/install-system.sh preview sddm
```

The default, `--qt auto`, looks for the following pairs in standard system locations:

| Qt | SDDM greeter | QML effects module |
|---|---|---|
| 6 (preferred) | `sddm-greeter-qt6` | `Qt5Compat.GraphicalEffects` |
| 5 (fallback) | `sddm-greeter` | `QtGraphicalEffects` |

Preview prints the selected Qt version, greeter, and module paths. If neither pair is available, it stops without writing anything. To force a version, pass `--qt 5` or `--qt 6` to **both** preview and install. An explicit version still needs its matching greeter and module; it never falls back.

The default config drop-in is installed here:

/etc/sddm.conf.d/90-dotfiles.conf

The generated theme is installed here:

/usr/local/share/sddm/themes/sugar-candy-dotfiles/

The main `/etc/sddm.conf` and distro-owned themes are left alone. If preview reports a higher-priority config conflict, resolve it before installing. For a different layout, pass the same `--config PATH` or `--theme-dir PATH` to preview and install. `--theme-dir` is the parent directory for the theme.

## 2. Install the selected variant

After a clean preview, install with the same options:

```bash
sudo ./scripts/install-system.sh install sddm
```

For example, to use Qt 5 even when both versions are available:

```bash
./scripts/install-system.sh preview sddm --qt 5
sudo ./scripts/install-system.sh install sddm --qt 5
```

Installation generates only the selected variant and does not restart SDDM. To update or switch versions later, preview and rerun install with the desired options.

## 3. Test the greeter before rebooting

The installer checks for required files but does not render the login screen. Run the command for the version reported by the installer, as your normal user. Adjust the theme path if you passed `--theme-dir`.

```bash
theme=/usr/local/share/sddm/themes/sugar-candy-dotfiles

# For Qt 6:
sddm-greeter-qt6 --test-mode --theme "$theme"

# For Qt 5 instead:
sddm-greeter --test-mode --theme "$theme"
```

Check that the custom theme actually appears, including the background and login form. If the preview fails or shows the default theme, don't reboot with the new config in place. Run `sudo ./scripts/install-system.sh uninstall sddm` (with the same destination overrides, if any). Otherwise, reboot when you’re ready to apply it.

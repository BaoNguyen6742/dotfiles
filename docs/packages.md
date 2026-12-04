# Package requirements and verification

This guide documents the user-level packages under `packages/`. Start with the installation workflow in the [main README](../README.md). Package names below follow Arch Linux where possible; packages from the AUR may have a `-git` suffix.

## Common commands

Preview one or more packages before installing them:

```bash
./scripts/stow.sh --simulate --verbose PACKAGE...
./scripts/stow.sh --verbose PACKAGE...
```

AGS, Hyprland, Dunst, Rofi, Waybar, WezTerm, Neovim, and btop use a symlink for the app directory when possible. `~/.config` itself stays a regular directory. Pi links just its `extensions` directory and `settings.json`; see [Pi configuration](pi.md) for migration. The [`agents` package](#agents) links the entire `~/.agents` directory when possible. Other packages, including Fish, use file-level links. With an AGS folder link, generated files live in the checkout but are Git-ignored.

```bash
readlink ~/.config/ags
readlink ~/.config/nvim
readlink ~/.config/fish/config.fish
readlink ~/.config/fish/fish_plugins
```

Existing real app directories aren't automatically replaced: Stow can link files inside them instead. For file-level links on a fresh install or restow, pass `--no-folding`.

### Switch an existing install to a folder link

Check for local-only files and differences first. Stop the app if it may write to its config while you move it. For example, to switch AGS from a regular directory to a folder link, run from the repository root in Bash:

```bash
backup=$(mktemp -d "$HOME/.dotfiles-config-backup.XXXXXX")
mv -- "$HOME/.config/ags" "$backup/ags"
./scripts/stow.sh --simulate --verbose ags
```

If the preview is clean, run `./scripts/stow.sh --verbose ags`. Keep the backup and restore only the local files you need. For AGS, run `./scripts/ags/setup.sh --generate-types` if you don't already have generated types in the checkout. To roll back a successful install, run `./scripts/stow.sh --delete ags`, then `mv -T -- "$backup/ags" "$HOME/.config/ags"`.

## Shell packages

### `bash`

- **Destination:** `~/.bash_aliases`
- **Requires:** Bash
- **Note:** `.bashrc` must source `~/.bash_aliases`; many distributions do this automatically.
- **Verify:** `bash -n ~/.bash_aliases && source ~/.bash_aliases`

### `fish-linux` and `fish-wsl`

- **Destination:** `~/.config/fish/config.fish`; `fish-linux` also links `~/.config/fish/fish_plugins`.
- **Requires:** Fish. For the Linux plugin list, install Fisher once if needed, then run `fisher update` from Fish to install or update the listed plugins. Stow only links the list; it does not download plugins.
- **Conflict:** install exactly one of these packages.
- **WSL note:** `fish-wsl` defines aliases for `notepad++.exe` and `clip.exe`.
- **Verify:** `fish -n ~/.config/fish/config.fish && exec fish`

## Desktop shell packages

### `hypr`

- **Destination:** `~/.config/hypr`
- **Core requirements:** Hyprland, Hypridle, Hyprlock, Hyprpaper, and `hyprpolkitagent`
- **Commands used by bindings/startup:** `wezterm`, `thunar`, `rofi`, `dunst`, `wl-paste`, `wl-copy`, `cliphist`, `grim`, `slurp`, `wpctl`, `brightnessctl`, `playerctl`, `fcitx5`, `nm-applet`, `jq`, and `systemctl`
- **Screenshot editor:** `satty` for the Lua config, or `swappy` for the legacy Hyprlang config.
- **Related packages:** install `ags`, `assets`, `dunst`, `rofi`, `wezterm`, and `desktop` for the complete setup.
- **Night-light shaders:** shared by AGS and Waybar under `~/.config/hypr/shaders/`. Both bars fall back to `~/.config/hypr/hypr_conf/shaders/` if a preset is missing from the new location.

With a Hyprland folder link, shaders added to the repo appear immediately. For an older file-linked Hyprland install, preview refreshed links with `./scripts/stow.sh --simulate --verbose --restow hypr`. Compare and back up any conflicts before removing `--simulate`. Leave real files alone and remove only obsolete links that pointed into this repository.

Important machine-specific settings:

- The Lua monitor layout lives in `hypr_lua/IO/monitors.lua`. List the displays left to right with their output selectors, explicit modes, and numeric scales. The config calculates positions from that order and the scaled widths. The optional `workspace` field sets that monitor's default workspace; `primary = true` anchors the layout at `0x0` and focuses that display at startup if connected. Unlisted displays use automatic mode, placement, and scaling. Use `return {}` for automatic settings on every display.
- If using the legacy Hyprlang entry point instead, adjust `hypr_conf/IO/core.conf` and `hypr_conf/Startup_and_Shutdown/core.conf`. The AGS workspace and night-light controls expect the Lua `hyprctl eval` API; use Waybar or adapt those controls on legacy Hyprland.
- `mouse:276` is a hardware-specific side-button binding. Review keyboard layout and pointer settings for the target machine.
- On non-Arch distros, check `XDG_MENU_PREFIX` in the environment module if Rofi's app menu is incomplete. Change or disable startup commands for services and apps you don't install, especially on non-systemd systems.
- The configuration expects the custom `UDEV Gothic 35NFLG` font. Install it separately or replace it with an available font. Install `assets` and the JetBrainsMono Nerd Font for Hyprlock.

To see monitor descriptions and supported modes on the target machine:

```bash
hyprctl monitors all
```

Verify the configuration syntax using the entry point for your Hyprland version:

```bash
# Lua configuration (verified with Hyprland 0.57 git on the source machine)
Hyprland --verify-config -c ~/.config/hypr/hyprland.lua

# On older releases that use Hyprlang instead of Lua
Hyprland --verify-config -c ~/.config/hypr/hyprland.conf
```

### `ags`

- **Destination:** `~/.config/ags`
- **Purpose:** GTK4 top bar used by the Hyprland startup configuration
- **Setup:** `./scripts/ags/setup.sh --generate-types`
- **Documentation:** see [AGS configuration](ags.md) for complete dependencies, hardware integration, development, and troubleshooting.

### `waybar`

- **Destination:** `~/.config/waybar`
- **Purpose:** fallback bar when AGS is unavailable
- **Requires:** Waybar, `wlogout`, NetworkManager, `nm-connection-editor`, PipeWire/WirePlumber, `wpctl`, `pactl`, `pavucontrol-qt`, `ip`, `awk`, and a Nerd Font
- **Hardware-specific helpers:**
  - `scripts/change_brightness.sh` expects DDC/CI buses `3`, `4`, and `5` and requires `ddcutil`.
  - `scripts/gpu.sh` is NVIDIA-specific and requires `nvidia-smi`.
  - `scripts/nightlight.sh` requires `hyprshade` and the shaders from the `hypr` package.

Check the machine-specific hardware before relying on those modules:

```bash
ddcutil detect
nvidia-smi
hyprshade current
```

Run individual helpers when troubleshooting:

```bash
~/.config/waybar/scripts/net_speed.sh
~/.config/waybar/scripts/gpu.sh usage
~/.config/waybar/scripts/change_brightness.sh
~/.config/waybar/scripts/nightlight.sh
```

### `dunst`

- **Destination:** `~/.config/dunst` (contains `dunstrc`)
- **Requires:** Dunst, `notify-send` (normally from `libnotify`), a Nerd Font, and the Adwaita icon theme
- **Optional:** `dmenu` is configured for notification context menus.
- **Verify:** start `dunst`, then run `notify-send "Dotfiles test" "Dunst is working"`.

### `rofi`

- **Destination:** `~/.config/rofi` (contains `config.rasi`)
- **Requires:** Rofi and a `material.rasi` theme in Rofi's theme search path. Arch's `rofi` package ships this theme; if your distro doesn't, place it in `~/.local/share/rofi/themes/` or select another installed theme.
- **Files mode:** requires `fd` for searching, `xdg-open` (from `xdg-utils`) to open results, and a Rofi version that discovers scripts in `~/.config/rofi/scripts/` (verified with Rofi 2.1).
- **Verify:** `rofi -show drun` and `rofi -show files`.

### `desktop`

This package manages GTK 3/4, Qt 5/6, Swappy, Swaylock, and MIME defaults.

- **Required applications:** `swappy`, `swaylock`, `qt5ct`, and `qt6ct` as applicable
- **Theme:** install the `gtk-theme` package below for `Material-Black-Blueberry-3.38`.
- **Icons:** install the separate `adwaita-icon-theme` package. The Material theme's artwork does not include the Adwaita icon set.
- **Fonts:** `UDEV Gothic 35NFLG` and `JetBrainsMono Nerd Font`
- **Assets:** install the `assets` package for the Swaylock background.
- **Portability:** `mimeapps.list` names applications installed on the source machine; unavailable handlers are harmless but should be reviewed on a new system.

Useful checks:

```bash
gtk4-demo  # optional GTK theme check
qt5ct
qt6ct
swappy --help
swaylock --help
```

### `gtk-theme`

- **Destination:** `~/.local/share/themes/Material-Black-Blueberry-3.38/`
- **Contains:** the upstream Material Black Blueberry theme, including its GTK 2/3 styles and theme artwork. It does not include a GTK 4 stylesheet, the Adwaita icon set, or any fonts. AGS uses Adwaita plus its own tracked stylesheet.
- **Source and license:** copied unchanged from Arch's `material-black-colors-theme` package (`1-1`), which lists [ArchBang Retro on SourceForge](https://sourceforge.net/projects/archbangretro/) as its upstream. See [`COPYING`](../packages/gtk-theme/.local/share/themes/Material-Black-Blueberry-3.38/COPYING) and the retained upstream notices.

To sync the look on another Linux machine, install your distro's `adwaita-icon-theme` package and the fonts above, then preview the Stow links:

```bash
./scripts/stow.sh --simulate --verbose desktop gtk-theme assets
```

If the preview is clean, rerun without `--simulate` and restart GTK apps. If your desktop's appearance settings override `settings.ini`, select `Material-Black-Blueberry-3.38` there as well. Stow installs the theme for your user only; it does not replace a system theme or change GDM or SDDM.

## Terminal and editor packages

### `wezterm`

- **Destination:** `~/.config/wezterm`
- **Requires:** WezTerm, Fish, and `JetBrainsMono Nerd Font`
- **Assets:** install `assets`; the background is `~/Documents/Pic/bg_2B.png`.
- **Verify:**

```bash
wezterm --config-file ~/.config/wezterm/wezterm.lua show-keys --lua >/dev/null
```

### `nvim`

- **Destination:** `~/.config/nvim`
- **Requires:** Neovim 0.12+, Tree-sitter CLI 0.26.1+, Git, `curl`, `tar`, and a C compiler
- **Recommended tooling:** `make`, `ripgrep`, `fd`, `unzip`, Node.js/npm, and Python/pip. Install Zig separately if using ZLS for Zig development.
- **Managed automatically:** `lazy.nvim` installs plugins; Mason installs configured language servers, formatters, and linters.
- **Documentation:** see the [Neovim package README](../packages/nvim/.config/nvim/README.md).

### `btop`

- **Destination:** `~/.config/btop` (contains `btop.conf`)
- **Requires:** btop
- **Portability:** sensor and GPU availability differ by machine; adjust selections in btop's options menu.
- **Verify:** `btop`

## Data and application packages

### `assets`

- **Destination:** `~/Documents/Pic`
- **Contains:** backgrounds used by Hyprlock, Swaylock, WezTerm, and SDDM, plus the optimized 512×512 `face-lock.png` avatar
- **Safety:** `face-lock.png` uses a distinct filename so an existing full-resolution `~/Documents/Pic/face.png` is never managed or replaced.
- **Note:** these are ordinary Git-tracked image files; installing the package only creates symlinks.

### `pi`

- **Destination:** `~/.pi/agent`
- **Security:** credentials, sessions, installed package caches, and runtime state are intentionally excluded.
- **Documentation:** see [Pi configuration](pi.md).

### `agents`

- **Destination:** `~/.agents/` (plural), separate from `~/.pi/agent/`. This package is independent of `pi`.
- **Source:** `packages/agents/.agents/`. It contains shared agent files and reusable skills under `skills/`. The MinIO skill needs Python 3.10+, `uv`, and a machine-local `~/Documents/Keys/Minio/key.json`.

On Linux or WSL, preview first and run the second command only if the preview is clean. The Windows Pi installer does not install this package.

```bash
./scripts/stow.sh --simulate --verbose agents
./scripts/stow.sh --verbose agents
```

When `~/.agents` is a directory symlink, files added anywhere under it land in the checkout, and files pulled from Git appear without a restow. Keep credentials and private runtime data outside the linked directory, and review `git status` before staging new files. Run `/reload` or restart Pi to discover skill changes.

Stow won't replace an existing regular directory with a symlink. To migrate, compare `~/.agents` with `packages/agents/.agents/` and remove any previous Stow links with `./scripts/stow.sh --delete agents`. If `~/.agents` still exists, move it to a backup outside `~/.agents`, and copy only the portable files you want to sync into `packages/agents/.agents/`. Keep the backup for any local-only files. Preview and install again, then verify with `readlink ~/.agents`. Use `--no-folding` on a fresh install if you prefer individual links and a separate local directory.

## System package

SDDM is intentionally separate from the user-level packages because it targets `/etc` and `/usr/local`. See the dedicated [SDDM guide](sddm.md).

## General troubleshooting

List symlinks under `~/.config` whose targets contain `dotfiles`. Folder links show up as directory entries; `find` does not descend into them by default:

```bash
find ~/.config -type l -lname '*dotfiles*' -print
```

Preview a refresh for packages that need it:

```bash
./scripts/stow.sh --simulate --verbose --restow PACKAGE...
```

If Stow reports a conflict, compare and back up that individual destination. Do not use `--adopt` unless you intend to import the destination's contents into Git and review the resulting diff.

# Dotfiles

Configuration shared between Linux (including Arch Linux and WSL) and Windows. Unix-like systems use [GNU Stow](https://www.gnu.org/software/stow/) to create symlinks from `$HOME` into this repository.

## Available packages

| Package | Destination | Use on |
|---|---|---|
| `bash` | `~/.bash_aliases` | Linux or WSL |
| `fish-linux` | `~/.config/fish/config.fish`, `~/.config/fish/fish_plugins` | Linux |
| `fish-wsl` | `~/.config/fish/config.fish` | WSL |
| `ags` | `~/.config/ags/` | Arch Linux with Hyprland |
| `hypr` | `~/.config/hypr/` | Arch Linux with Hyprland |
| `nvim` | `~/.config/nvim/` | Linux or WSL with Neovim 0.12+ |
| `wezterm` | `~/.config/wezterm/` | Arch Linux |
| `dunst` | `~/.config/dunst/` | Arch Linux |
| `rofi` | `~/.config/rofi/` | Arch Linux |
| `btop` | `~/.config/btop/` | Linux or WSL |
| `waybar` | `~/.config/waybar/` | Arch Linux; fallback for AGS |
| `desktop` | GTK, Qt, Swappy, Swaylock, and MIME defaults | Arch Linux |
| `gtk-theme` | `~/.local/share/themes/Material-Black-Blueberry-3.38/` | Linux with GTK 2/3 apps |
| `assets` | `~/Documents/Pic/` | Images used by Hyprlock, Swaylock, and WezTerm |
| `pi` | `~/.pi/agent/` | Arch Linux or WSL |
| `agents` | `~/.agents/` | Linux or WSL; optional shared agent files and skills |

AGS, Hyprland, Neovim, WezTerm, Dunst, Rofi, btop, and Waybar use **app-folder symlinks** when the destination is free. `~/.config` itself stays a regular directory. Pi links its `extensions` directory when possible and keeps the rest of `~/.pi/agent` local except for its `settings.json` link. The `agents` package links the whole `~/.agents` directory when the destination is free. Fish and other packages use **file-level symlinks** so local state stays separate. Do not install `fish-linux` and `fish-wsl` together; they share `config.fish`. See [`docs/packages.md`](docs/packages.md) for verification and migration from file-level links.

## Install on Arch Linux

### 1. Install Git and GNU Stow

```bash
sudo pacman -S --needed git stow
```

### 2. Clone the repository

```bash
git clone https://github.com/BaoNguyen6742/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
```

### 3. Preview the installation

Preview the Arch app and shell configs. This does not install the optional `desktop` or `gtk-theme` packages:

```bash
./scripts/stow.sh --simulate --verbose \
  bash fish-linux ags hypr nvim wezterm dunst rofi btop waybar pi
```

The preview does not modify your home directory. If Stow reports a conflict, back up or remove the existing destination and run the preview again. For example:

```bash
mv ~/.bash_aliases ~/.bash_aliases.pre-stow
```

Handle each reported path individually. Do not use `stow --adopt` unless you intend to replace the repository version with the existing local file and will review the resulting Git diff.

### 4. Create the symlinks

```bash
./scripts/stow.sh --verbose \
  bash fish-linux ags hypr nvim wezterm dunst rofi btop waybar pi
```

Waybar is a fallback for AGS; omit it if you don't use it. The `desktop`, `gtk-theme`, and `assets` packages can be previewed and installed separately.

You can install only selected packages by listing fewer names. For example:

```bash
./scripts/stow.sh --verbose bash fish-linux
```

### 5. Finish setup

Reload the installed shell configuration:

```bash
source ~/.bash_aliases  # when using Bash
exec fish               # when using Fish
```

For Linux Fish plugins, install Fisher once if it isn't already installed, then run `fisher update` from Fish. Stow links `fish_plugins` but doesn't download plugins or change your saved Fish variables.

If you installed AGS, generate its Astal TypeScript definitions (Git-ignored when using a folder link):

```bash
./scripts/ags/setup.sh --generate-types
```

Restart Pi after installing the `pi` package, then authenticate with `/login` if needed. To link `~/.agents` too, preview `./scripts/stow.sh --simulate --verbose agents` and rerun without `--simulate`. See the [`agents` package guide](docs/packages.md#agents) to migrate an existing directory.

The `assets` package installs the images required by Hyprlock, Swaylock, and WezTerm:

```text
~/Documents/Pic/bg_2B_sddm.png
~/Documents/Pic/bg_2B.png
~/Documents/Pic/face-lock.png
```

If you don't already have the images at those paths, preview `./scripts/stow.sh --simulate --verbose assets`, then rerun it without `--simulate` after resolving any conflicts. The `face-lock.png` filename leaves an existing full-resolution `face.png` untouched. For the optional Material GTK theme, pair `desktop` with `gtk-theme` and install the Adwaita icon theme (`adwaita-icon-theme`) and [fonts](docs/packages.md#desktop) separately.

## Install on other Linux distributions

Install Git, GNU Stow, and the apps you want to configure. For example:

```bash
# Debian / Ubuntu
sudo apt update
sudo apt install git stow fish btop

# Fedora
sudo dnf install git stow fish btop
```

Clone the repository as above, then preview and install a small set of packages:

```bash
./scripts/stow.sh --simulate --verbose bash fish-linux btop
./scripts/stow.sh --verbose bash fish-linux btop
```

Only run the second command after reviewing the preview and backing up any conflicting files. If your `~/.bashrc` doesn't already source `~/.bash_aliases`, add `[ -r "$HOME/.bash_aliases" ] && . "$HOME/.bash_aliases"` to it.

Add `nvim` separately if you have Neovim 0.12+ and Tree-sitter CLI 0.26.1+. Install desktop packages only if you use the corresponding applications. In particular, the Arch Hyprland and AGS setup is not a generic desktop profile: check app versions, dependencies, and monitor settings in [`docs/packages.md`](docs/packages.md) first.

## Install the SDDM system configuration

On a Linux machine with SDDM already installed, this installer copies a local config drop-in and the `sugar-candy-dotfiles` theme as root-owned files. It does not create symlinks, replace `/etc/sddm.conf`, or require a particular package manager.

From the repository root, preview and install. The installer prefers a compatible Qt 6 greeter and falls back to Qt 5; use `--qt 5` or `--qt 6` on both commands to override it.

```bash
./scripts/install-system.sh preview sddm
sudo ./scripts/install-system.sh install sddm
```

Only run the second command if the preview is clean. The installer does not restart SDDM. Use the [SDDM installation guide](docs/sddm.md) to test the generated theme with the selected greeter before rebooting.

## Install on WSL

### 1. Install Git and GNU Stow

On Ubuntu or Debian-based WSL distributions:

```bash
sudo apt update
sudo apt install git stow
```

### 2. Clone and preview

```bash
git clone https://github.com/BaoNguyen6742/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./scripts/stow.sh --simulate --verbose bash fish-wsl pi
```

Back up any conflicting destination files reported by Stow, then install:

```bash
./scripts/stow.sh --verbose bash fish-wsl pi
```

Reload your shell with `source ~/.bash_aliases` or `exec fish`. See [`docs/fish-wsl.md`](docs/fish-wsl.md) for the WSL-specific Fish configuration.

## Install Pi configuration on Windows

GNU Stow is not required on Windows. Clone the repository, open PowerShell in it, and run the copy-and-backup installer:

```powershell
git clone https://github.com/BaoNguyen6742/dotfiles.git "$HOME\.dotfiles"
Set-Location "$HOME\.dotfiles"

# Preview without changing files
.\scripts\pi\install.ps1 -DryRun

# Install
.\scripts\pi\install.ps1
```

If PowerShell blocks script execution for the current process:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
```

Restart Pi after installation and authenticate with `/login`. See [`docs/pi.md`](docs/pi.md) for details.

## Updating

Run `git pull` from your checkout. Changes inside linked app folders appear immediately, including added and removed files. Reload or restart the apps you want to refresh; for AGS, run `~/.config/ags/scripts/restart.sh`.

If files were added or removed in a **file-linked** package, preview and refresh links for just the affected packages. For example, on Linux:

```bash
./scripts/stow.sh --simulate --verbose --restow bash fish-linux pi
./scripts/stow.sh --verbose --restow bash fish-linux pi
```

Adjust the package list to match your install. On WSL, use `fish-wsl` instead of `fish-linux`. Run `fisher update` from Fish if the Linux plugin list changed. On Windows, run `git pull` and rerun `scripts/pi/install.ps1`.

## Uninstalling

Remove a package's symlinks without deleting repository files:

```bash
cd ~/.dotfiles
./scripts/stow.sh --delete ags
```

List multiple package names to remove several packages at once.

## AGS notes

The optional CPU wattage helper requires privilege escalation and can be installed separately:

```bash
./scripts/ags/setup.sh --install-rapl-helper
```

`~/.config/ags` normally links to the project's AGS directory. Source edits appear directly in `git diff`; generated `@girs/` and `node_modules/` are Git-ignored. See [`docs/ags.md`](docs/ags.md) for setup and troubleshooting.

## Repository layout

```text
packages/
├── bash/
├── fish-linux/
├── fish-wsl/
├── ags/
├── hypr/
├── nvim/
├── wezterm/
├── dunst/
├── rofi/
├── btop/
├── waybar/
├── desktop/
├── gtk-theme/
├── assets/
├── pi/
└── agents/
system-packages/
└── sddm/
scripts/
├── stow.sh
├── install-system.sh
├── system/
├── ags/setup.sh
└── pi/install.ps1
docs/
```

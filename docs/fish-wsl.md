# Fish on WSL

Install the WSL-specific Fish package from the repository root:

```bash
./scripts/stow.sh --simulate --verbose fish-wsl
./scripts/stow.sh --verbose fish-wsl
```

Stow links `~/.config/fish/config.fish` without replacing the whole Fish directory. This WSL package does not manage the Linux Fisher plugin list. Do not install `fish-linux` at the same time because both packages manage `config.fish`.

This configuration expects Notepad++ as its editor. Change the editor setting in `packages/fish-wsl/.config/fish/config.fish` if needed.

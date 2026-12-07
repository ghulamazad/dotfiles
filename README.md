# dotfiles

Personal Hyprland desktop on NixOS: Hyprland, Quickshell, Neovim, Ghostty, tmux, and zsh.

## Layout

```
dotfiles/
├── .config/
│   ├── hypr/  quickshell/  nvim/  ghostty/  btop/  tmux/
│   ├── lazygit/  git/  tmux-sessionizer/
│   └── starship.toml
├── .local/scripts/        # copied to ~/.local/scripts
├── Pictures/wallpapers/   # copied to ~/Pictures/wallpapers
├── .zshrc
├── .zsh/
├── .stow-local-ignore     # files Stow must not link
├── .gitignore
└── stow.sh                # deploy script
```

## How it is deployed

| What | How | Why |
|---|---|---|
| Everything under `.config/`, `.zshrc`, `.zsh/` | Symlinked by Stow | Live editing, no drift between repo and system |
| `.local/scripts/` | Copied (always overwritten) | Scripts stay independent of the repo |
| `Pictures/wallpapers/` | Copied (only new or newer files) | Large files, local additions are kept |

#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
REPO="$PWD"

# Symlinked: everything except scripts and wallpapers (see .stow-local-ignore)
stow -R -v -d "$(dirname "$REPO")" -t "$HOME" "$(basename "$REPO")"

# Copied: scripts are always refreshed, wallpapers only when new or newer
mkdir -p "$HOME/.local/scripts" "$HOME/Pictures/wallpapers"
cp -a scripts/. "$HOME/.local/scripts/"
cp -au Pictures/wallpapers/. "$HOME/Pictures/wallpapers/"

#!/bin/bash
# reset.sh — remove the symlinks setup.sh created (stow --delete).
# Only links are removed: your files, ~/.gitconfig, ~/.zsh_private, ~/.zsh_os,
# installed tools and the *.pre-dotfiles backups made by setup.sh stay put.
set -euo pipefail

dotfiles_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

packages=(zsh zellij ruby nvim bin gpg misc mise git claude codex hammerspoon ghostty)

for pkg in "${packages[@]}"; do
  stow --dir="$dotfiles_dir" --target="$HOME" --delete "$pkg"
  echo "  unlinked: $pkg"
done

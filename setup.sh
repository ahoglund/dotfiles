#!/bin/bash
# setup.sh — symlink dotfiles into $HOME using GNU Stow.
# Safe to run multiple times (--restow removes stale links first).
set -euo pipefail

dotfiles_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
os=$(uname -s)

if ! command -v stow &>/dev/null; then
  echo "GNU Stow is required. Install it with: brew install stow (macOS) or pacman -S stow (Arch)"
  exit 1
fi

# --no-folding: always create real directories and link individual files.
# Without it, stow links whole directories when the target doesn't exist yet
# (e.g. ~/.claude on a fresh machine), and apps then write runtime state into
# this repo.
stow_pkg() {
  stow --dir="$dotfiles_dir" --target="$HOME" --restow --no-folding \
    --ignore='\.DS_Store' "$1"
  echo "  stowed: $1"
}

# Move a plain file out of the way so stow can replace it with a symlink.
# Symlinks (ours, from a previous run) are left alone.
adopt() {
  local path="$1"
  if [[ -f "$path" && ! -L "$path" ]]; then
    mv -f "$path" "$path.pre-dotfiles"
    echo "  backed up: $path -> $path.pre-dotfiles"
  fi
}

# ─── Legacy cleanup ───────────────────────────────────────────────────────────
# The pre-stow version of these dotfiles used absolute symlinks into this repo.
# Stow only creates relative links, so any absolute link into the repo is stale.
echo "==> Cleaning up legacy links..."

# Keep ~/.gitconfig's contents (it holds [user]) by turning it into a real file.
if [[ -L "$HOME/.gitconfig" && "$(readlink "$HOME/.gitconfig")" == "$dotfiles_dir"/* ]]; then
  cp "$HOME/.gitconfig" "$HOME/.gitconfig.tmp"
  mv -f "$HOME/.gitconfig.tmp" "$HOME/.gitconfig"
  echo "  materialized: ~/.gitconfig"
fi

shopt -s nullglob dotglob
for link in "$HOME"/* "$HOME"/.config/* "$HOME"/.config/fish/*; do
  [[ -L "$link" ]] || continue
  target=$(readlink "$link")
  if [[ "$target" == "$dotfiles_dir"/* ]]; then
    rm "$link"
    echo "  removed: $link -> $target"
  fi
done
shopt -u nullglob dotglob

# Points at /gitignore.global (repo-relative path mistake in the old setup).
if [[ -L "$HOME/.gitignore.global" && ! -e "$HOME/.gitignore.global" ]]; then
  rm "$HOME/.gitignore.global"
  echo "  removed: ~/.gitignore.global (broken)"
fi

# ─── Neovim base (LazyVim) ────────────────────────────────────────────────────
# Omarchy ships LazyVim on Linux; elsewhere bootstrap the starter so the
# personal overlay in nvim/ has something to sit on. Must run before stowing nvim.
nvim_dir="$HOME/.config/nvim"
if [[ ! -e "$nvim_dir" ]]; then
  echo "==> Installing LazyVim starter into ~/.config/nvim..."
  git clone --depth=1 https://github.com/LazyVim/starter "$nvim_dir"
  rm -rf "$nvim_dir/.git"
elif [[ ! -f "$nvim_dir/lua/config/lazy.lua" ]]; then
  echo "  warning: ~/.config/nvim exists but isn't LazyVim — the nvim overlay may not load"
fi

# ─── Link packages ────────────────────────────────────────────────────────────
echo "==> Linking dotfiles..."

adopt "$HOME/.zshrc"
adopt "$HOME/.zprofile"
stow_pkg zsh

adopt "$HOME/.config/zellij/config.kdl"
stow_pkg zellij

stow_pkg ruby

# Omarchy / LazyVim starter create these as plain files.
adopt "$HOME/.config/nvim/lua/config/options.lua"
adopt "$HOME/.config/nvim/lua/config/keymaps.lua"
adopt "$HOME/.config/nvim/lua/config/autocmds.lua"
stow_pkg nvim

stow_pkg bin
stow_pkg gpg

adopt "$HOME/.config/starship.toml"
stow_pkg misc

stow_pkg mise
stow_pkg git

adopt "$HOME/.claude/settings.json"
adopt "$HOME/.claude/CLAUDE.md"
stow_pkg claude

adopt "$HOME/.codex/AGENTS.md"
stow_pkg codex

# macOS-only packages (Omarchy manages the terminal and windows on Linux)
if [[ "$os" == "Darwin" ]]; then
  stow_pkg hammerspoon
  stow_pkg ghostty
fi

# ─── Git config ───────────────────────────────────────────────────────────────
# Shared settings live in ~/.config/git/config (stowed above). ~/.gitconfig only
# holds machine-specific bits: identity and credential helper.
if [[ ! -f "$HOME/.gitconfig" ]]; then
  echo "==> Generating ~/.gitconfig from template..."

  if [[ "$os" == "Darwin" ]]; then
    GIT_CREDENTIAL='osxkeychain'
  else
    GIT_CREDENTIAL='cache'
  fi

  sed "s/GIT_CREDENTIAL_HELPER/$GIT_CREDENTIAL/g" \
    "$dotfiles_dir/gitconfig.example" > "$HOME/.gitconfig"

  if [[ -z "${CODESPACES:-}" ]]; then
    cat >> "$HOME/.gitconfig" <<'EOF'
[url "git@github.com:"]
  insteadOf = https://github.com/
EOF
  fi
  echo "  Set your identity: git config --global user.name ... && git config --global user.email ..."
fi

# An excludesfile pointing at a missing file stops git from falling back to
# ~/.config/git/ignore, so drop it.
excludes=$(git config --global --get core.excludesfile || true)
if [[ -n "$excludes" && ! -f "${excludes/#\~/$HOME}" ]]; then
  git config --global --unset core.excludesfile
  echo "  unset core.excludesfile ($excludes does not exist)"
fi

# ─── Private / OS-specific zsh files ──────────────────────────────────────────
# These are gitignored — put secrets, tokens, or machine-specific config here.
touch "$HOME/.zsh_private"
touch "$HOME/.zsh_os"

echo "==> Done. Open a new shell or run: source ~/.zshrc"

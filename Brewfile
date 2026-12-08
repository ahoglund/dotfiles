# Brewfile — macOS only
# For Linux (Arch/Omarchy), see packages.arch

# Core
brew "openssl"
brew "stow"
brew "starship"
brew "mise"        # Node, Ruby, Codex CLI, ... (see mise/.config/mise/config.toml)
brew "neovim"
brew "gcc"
brew "zellij"
brew "gnupg" unless File.executable? "/usr/local/bin/gpg"
brew "yarn"

# Search & code tools (used by both humans and AI agents)
brew "ripgrep"
brew "fd"
brew "ast-grep"    # structural search/replace
brew "ctags"
brew "fzf"
brew "jq"
brew "shellcheck"
brew "uv"          # Python + uvx (MCP servers, scripts)

# Git & review
brew "gh"
brew "git-delta"   # pager for diffs (configured in git/.config/git/config)
brew "lazygit"     # LazyVim <leader>gg

# Apps
cask "ghostty"
cask "ollama-app"  # local models (serves on :11434)

# brew "go"
# brew "rust"
# brew "gnu-sed"   # uncomment if you need GNU sed on macOS

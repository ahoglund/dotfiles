# Global instructions (all projects)

Shared by Claude Code (~/.claude/CLAUDE.md) and Codex (~/.codex/AGENTS.md).
Source: ~/dotfiles/claude/.claude/CLAUDE.md.

## Environment
- Machines: macOS (Homebrew) and Arch Linux / Omarchy (pacman). Shell: zsh.
  Terminal: Ghostty + zellij. Editor: Neovim (LazyVim).
- Runtimes come from mise (global `~/.config/mise/config.toml`; per project
  `.mise.toml`, `.ruby-version`, `.nvmrc`). Don't use rbenv/nvm/pyenv, and never
  `sudo gem` / `sudo npm`.
- Python: use `uv` (`uv run`, `uv add`, `uvx`), not bare `pip`.
- Search: `rg`, `fd`, and `ast-grep` for structural search/rewrites. JSON: `jq`.
- GitHub: use `gh` for PRs, issues, and CI logs.
- Usual stacks: Ruby/Rails (RSpec), Go, Elixir, JavaScript/TypeScript.
- Dotfiles live in ~/dotfiles (GNU Stow). Edit config there, not the symlinks in ~.

## Working style
- Ask before installing global packages or making system-level changes
  (brew/pacman, global npm/gem, editing dotfiles).
- Don't commit, push, or open PRs unless asked. On the default branch, branch first.
- Run the project's own test and lint commands; prefer the narrowest test that
  covers the change.
- Match the surrounding code style; don't reformat unrelated code.

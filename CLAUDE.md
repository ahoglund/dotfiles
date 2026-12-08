# Dotfiles — Claude Context

Personal dotfiles for Drew. Targets **macOS** and **Linux (Arch/Omarchy)**.

## Structure

GNU Stow layout — each top-level directory is a stow package. `setup.sh` links each one into `$HOME` with `stow --no-folding` (always real directories + per-file links).

```
bin/         → ~/bin/  (ai-notify, truecolor, git-find-large-files)
claude/      → ~/.claude/{settings.json,CLAUDE.md,statusline.sh}
codex/       → ~/.codex/AGENTS.md  (repo symlink → claude/.claude/CLAUDE.md)
ghostty/     → ~/.config/ghostty/config                (macOS only)
git/         → ~/.config/git/{config,ignore}, ~/.git_template/
gpg/         → ~/.gnupg/
hammerspoon/ → ~/.hammerspoon/                          (macOS only)
mise/        → ~/.config/mise/config.toml  (global Node, Ruby, Codex CLI)
misc/        → ~/.config/starship.toml, ~/.config/yamllint/, ~/.ctags, ~/.clipper.json
nvim/        → ~/.config/nvim/lua/config/ + lua/plugins/personal.lua
ruby/        → ~/.gemrc, ~/.irbrc
zellij/      → ~/.config/zellij/{config.kdl,layouts/ai.kdl}
zsh/         → ~/.zshrc, ~/.zprofile
```

Non-stow files at repo root: `Brewfile`, `packages.arch`, `install.sh`, `setup.sh`, `reset.sh`, `gitconfig.example`, `script/`.

## Key Design Decisions

**Shell:** Zsh + Oh-My-Zsh. Plugins: `zsh-autosuggestions`, `zsh-syntax-highlighting`, `zsh-history-substring-search`, `fzf`, `z`, `git`. Prompt: Starship (`misc/.config/starship.toml`). `mise activate` lives in `.zshrc` (not `.zprofile`) because zellij panes aren't login shells.

**Package management:**
- macOS: Homebrew (`Brewfile`)
- Linux: pacman (`packages.arch`) — no Homebrew on Linux
- Runtimes: `mise` on both platforms. Global versions in `mise/.config/mise/config.toml` (Node, Ruby, and the Codex CLI via the `npm:` backend). `.ruby-version`/`.nvmrc` are honored. Per-project overrides go in a `.mise.toml` in that repo.
- Claude Code: native installer (`~/.local/bin/claude`, auto-updates), run by `install.sh`.

**AI tooling:**
- `claude/.claude/settings.json` is the tracked user settings file: model, plugins, permission allow/deny lists, statusline, and a `Notification` hook → `~/bin/ai-notify` (osascript on macOS, notify-send on Linux). Claude Code may write to it (e.g. `/model`, plugin installs), so changes show up in `git diff` here.
- `claude/.claude/CLAUDE.md` holds global agent instructions, shared with Codex through the `codex/.codex/AGENTS.md` symlink. Keep it short and tool/workflow focused.
- Don't track `~/.claude.json` or `~/.codex/config.toml`: the apps rewrite them with machine-specific state.
- Ollama: `ollama-app` cask (macOS) / `ollama` (Arch).
- Shell aliases: `cl`, `clc` (continue), `clr` (resume), `clw <name>` (worktree), `zai` (zellij AI layout).

**Multiplexer:** Zellij. `config.kdl` starts in **locked** mode, so every key reaches Claude Code and nvim. Ctrl+g unlocks; then a single letter picks a mode (p/t/n/h/s/o, d detach) and every action returns to locked. The keybinds block was generated from `zellij setup --dump-config` (v0.43) by replacing return mode `"Normal"` with `"Locked"`; regenerate the same way after major zellij upgrades. Claude Code's external editor is reachable as `ctrl+x ctrl+e` (its default chord), because zellij takes Ctrl+g.

**Terminal:** Ghostty on macOS (`macos-option-as-alt` so Alt shortcuts reach apps). On Linux, Omarchy owns the terminal config.

**Editor:** Neovim + LazyVim. Omarchy provides the base on Linux; elsewhere `setup.sh` clones `LazyVim/starter` into `~/.config/nvim` if it doesn't exist. Dotfiles only link a personal overlay:
- `nvim/.config/nvim/lua/config/options.lua` — vim options
- `nvim/.config/nvim/lua/config/keymaps.lua` — keymaps (vim-test under `<leader>t`)
- `nvim/.config/nvim/lua/config/autocmds.lua` — strip whitespace, tabs→spaces
- `nvim/.config/nvim/lua/plugins/personal.lua` — claudecode.nvim (`<leader>a…`), vim-test, vim-rails, etc. No Copilot.

**vim-test strategy:** custom `zellij` strategy — runs tests in a zellij floating pane when inside a zellij session (`$ZELLIJ` env var present), falls back to a nvim terminal split otherwise.

**Git:** shared settings (aliases, delta pager, zdiff3, rerere, autoSetupRemote) are in `git/.config/git/config`, and global ignores in `git/.config/git/ignore`. `~/.gitconfig` holds only machine-specific bits (user, credential helper). `setup.sh` generates it from `gitconfig.example` if it's missing. Never commit a generated gitconfig.

**Private/OS config:** `~/.zsh_private` (secrets, tokens) and `~/.zsh_os` (machine-specific) are touched by `setup.sh` and gitignored.

## Install / Setup

```bash
./install.sh   # fresh machine — packages, OMZ, Claude Code, chsh, links, mise install
./setup.sh     # already bootstrapped — just re-links stow packages
./reset.sh     # remove the links (stow --delete); leaves files and tools alone
```

`setup.sh` is idempotent (`stow --restow`). Safe to re-run. On each run it also:
- removes legacy *absolute* symlinks into this repo (stow only makes relative ones)
- turns a symlinked `~/.gitconfig` into a real file
- unsets a `core.excludesfile` that points at a missing file

## Plain files that block stow

Stow won't replace a plain file with a link. `setup.sh` calls `adopt <path>` before the relevant `stow_pkg`, which moves a plain file to `<path>.pre-dotfiles` (symlinks are left alone). Currently adopted:
- `~/.zshrc`, `~/.zprofile`
- `~/.config/zellij/config.kdl`
- the Omarchy/LazyVim stubs `~/.config/nvim/lua/config/{options,keymaps,autocmds}.lua`
- `~/.config/starship.toml`
- `~/.claude/{settings.json,CLAUDE.md}`, `~/.codex/AGENTS.md`

If a new package conflicts with an existing file, add an `adopt` line for it.

## Adding a New Config

1. Create a stow package directory: `mkdir -p newpkg/.config/newpkg/`
2. Put config files inside it
3. Add `stow_pkg newpkg` to `setup.sh` (and the package name to `reset.sh`)
4. Add the package to `Brewfile` (macOS) and/or `packages.arch` (Linux)

## OS Notes

- `hammerspoon` and `ghostty` stow packages are macOS-only (guarded in `setup.sh`)
- GNU sed path (`/opt/homebrew/opt/gnu-sed/libexec/gnubin`) is macOS-only, guarded in `.zshrc`
- Homebrew is macOS only — do not add it to the Linux path
- Omarchy (Linux) handles window management via Hyprland — no equivalent of Hammerspoon needed
- Linux hasn't been re-tested since the `--no-folding` switch. The first `./setup.sh` on Omarchy should unfold any previously folded directory links.

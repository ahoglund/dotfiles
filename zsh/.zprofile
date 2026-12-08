# .zprofile — login shell only (runs once per login session)
# PATH and tool initializations that should only happen once.

# ─── Homebrew (macOS only) ────────────────────────────────────────────────────
if [[ "$(uname -s)" == "Darwin" ]]; then
  [[ -f /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# mise is activated in .zshrc, not here: its prompt hooks must be set up in
# every interactive shell (zellij panes are not login shells).

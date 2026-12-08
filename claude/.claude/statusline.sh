#!/usr/bin/env bash
# Claude Code status line: [Model]  dir   branch  ctx 12%
# Receives session JSON on stdin — https://code.claude.com/docs/en/statusline
set -euo pipefail

input=$(cat)
dir=$(jq -r '.workspace.current_dir // .cwd // empty' <<<"$input")

# --no-optional-locks: don't contend for index.lock with agents running git
branch=$(git --no-optional-locks -C "${dir:-.}" branch --show-current 2>/dev/null || true)

jq -r --arg branch "$branch" '
  [ "[\(.model.display_name // "?")]",
    ((.workspace.current_dir // .cwd // "") | split("/") | last),
    (if $branch != "" then " \($branch)" else empty end),
    (if .context_window.used_percentage != null
       then "ctx \(.context_window.used_percentage | floor)%" else empty end)
  ] | join("  ")
' <<<"$input"

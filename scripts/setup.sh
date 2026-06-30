#!/usr/bin/env bash
#
# setup.sh — install tmux + the `tm` one-session-per-folder helper on a remote box.
#
# Run this ON THE BOX, as the user you SSH in as (it edits that user's ~/.bashrc).
# Pass --with-claude to also install Claude Code globally.
#
#   bash scripts/setup.sh                 # tmux + tm helper
#   bash scripts/setup.sh --with-claude   # + Claude Code (needs Node + npm)

set -euo pipefail

WITH_CLAUDE="false"
[[ "${1:-}" == "--with-claude" ]] && WITH_CLAUDE="true"

BASHRC="${HOME}/.bashrc"

# --- tmux ---------------------------------------------------------------------
if ! command -v tmux >/dev/null 2>&1; then
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update -y && sudo apt-get install -y tmux
  elif command -v brew >/dev/null 2>&1; then
    brew install tmux
  else
    echo "!! Could not find apt-get or brew — install tmux manually, then re-run." >&2
    exit 1
  fi
fi
echo ">> tmux: $(tmux -V)"

# --- tm helper + auto-attach in ~/.bashrc (idempotent) ------------------------
MARKER="# >>> remote-claude-code-tmux helper >>>"
if ! grep -qF "${MARKER}" "${BASHRC}" 2>/dev/null; then
  cat >> "${BASHRC}" <<'EOF'

# >>> remote-claude-code-tmux helper >>>
# tmux session per folder. `tm` (no args) attaches to / creates a session
# named after the current dir's basename. `tm name` overrides the name.
# Works whether already inside tmux (uses switch-client) or outside it.
tm() {
  command -v tmux >/dev/null 2>&1 || { echo "tmux not installed"; return 1; }
  local name="${1:-$(basename "$PWD")}"
  name="${name//./-}"
  name="${name//:/-}"
  if [ -n "$TMUX" ]; then
    tmux has-session -t "$name" 2>/dev/null || tmux new-session -d -s "$name" -c "$PWD"
    tmux switch-client -t "$name"
  else
    tmux attach -t "$name" 2>/dev/null || tmux new -s "$name" -c "$PWD"
  fi
}

# Auto-attach on interactive login only (keeps scp/rsync/scripted ssh working).
if command -v tmux >/dev/null 2>&1 && [ -z "$TMUX" ] && [[ $- == *i* ]]; then
  tm
fi
# <<< remote-claude-code-tmux helper <<<
EOF
  echo ">> Added tm() + auto-attach to ${BASHRC}"
else
  echo ">> tm helper already present in ${BASHRC} (skipped)"
fi

# --- Claude Code (optional) ---------------------------------------------------
if [[ "${WITH_CLAUDE}" == "true" ]]; then
  if ! command -v node >/dev/null 2>&1; then
    echo "!! Node/npm not found — install Node first, then re-run with --with-claude." >&2
    exit 1
  fi
  npm install -g @anthropic-ai/claude-code
  echo ">> Claude Code installed. Start it inside a tmux session: cd <project> && tm && claude"
fi

cat <<EOF

================================================================================
 Done. New shells get the tm helper (or run: source ${BASHRC}).
 Usage:  cd <project> && tm     then   claude
 Detach: Ctrl-b d   (it keeps running)   Reattach: reconnect, or run tm
================================================================================
EOF

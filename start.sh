#!/bin/bash
# Start Claude Code with the VisionClaude channel.
# Approval prompts stay on: only VisionClaude's reply tools are pre-approved
# (see session/.claude/settings.local.json, written by ./setup.sh).
set -e
cd "$(dirname "$0")/session" 2>/dev/null || { echo "Run ./setup.sh first. / Primero corre ./setup.sh."; exit 1; }

# Claude Code's native installer puts `claude` in ~/.local/bin, which isn't on the
# PATH of every shell (new terminals often miss it). Look there too.
CLAUDE_BIN="$(command -v claude || true)"
if [[ -z "$CLAUDE_BIN" && -x "$HOME/.local/bin/claude" ]]; then CLAUDE_BIN="$HOME/.local/bin/claude"; fi
if [[ -z "$CLAUDE_BIN" ]]; then
  echo "Claude Code not found. Install it: https://claude.com/claude-code"
  echo "No se encontró Claude Code. Instálalo: https://claude.com/claude-code"
  exit 1
fi

if [[ "${LANG:-}" == es* ]] || defaults read -g AppleLanguages 2>/dev/null | sed -n 2p | grep -qE '^[[:space:]]*"?es'; then
  echo "Acepta el aviso de «development channel». Mientras corre, no cambies el renderer ni reconectes con /mcp:"
  echo "Claude Code pierde el channel y deja de contestarle a los lentes (si pasa, cierra con /exit y vuelve a correr ./start.sh)."
else
  echo "Accept the development-channel prompt. While it runs, don't switch the renderer or reconnect with /mcp:"
  echo "Claude Code drops the channel and stops answering the glasses (if that happens, /exit and run ./start.sh again)."
fi

# Spoken replies need speed more than depth: default to Sonnet at medium effort (in a test with real glasses photos it answered as fast as low effort, and read small text better).
# Override per run (./start.sh --model opus --effort high) or with
# VC_MODEL / VC_EFFORT in your shell.
EXTRA=()
[[ " $* " == *" --model "* || " $* " == *" --model="* ]] || EXTRA+=(--model "${VC_MODEL:-sonnet}")
[[ " $* " == *" --effort "* || " $* " == *" --effort="* ]] || EXTRA+=(--effort "${VC_EFFORT:-medium}")

# caffeinate -i keeps the Mac from idle-sleeping while the session runs, so the
# glasses can still reach it when you're away from home (it stops when you quit).
exec caffeinate -i "$CLAUDE_BIN" --dangerously-load-development-channels "server:visionclaude" "${EXTRA[@]}" "$@"

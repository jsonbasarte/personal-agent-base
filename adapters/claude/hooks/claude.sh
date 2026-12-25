#!/usr/bin/env bash
# Verify gate adapter for Claude Code. Usage: claude.sh prompt|finish
. "$(dirname "${BASH_SOURCE[0]}")/verify-gate.sh"

GATE_TOOL="claude"
# UserPromptSubmit also fires when a background subagent reports back.
GATE_INTERNAL_PROMPT="<task-notification"
gate_read_input

case "${1:-}" in
  prompt) # UserPromptSubmit
    gate_prompt
    ;;
  finish) # Stop
    # The session is only paused while subagents run. Check when they are done.
    if ! printf '%s' "$GATE_INPUT" | grep -qE '"type"[[:space:]]*:[[:space:]]*"(subagent|workflow)"'; then
      gate_finish
    fi
    ;;
esac

case "$GATE_RESULT" in
  block) printf '{"decision":"block","reason":"%s"}\n' "$GATE_MESSAGE" ;;
  warn) printf '{"systemMessage":"%s"}\n' "$GATE_MESSAGE" ;;
  *) printf '{}\n' ;;
esac

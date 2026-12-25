#!/usr/bin/env bash
# Verify gate adapter for Codex. Usage: codex.sh prompt|finish
. "$(dirname "${BASH_SOURCE[0]}")/verify-gate.sh"

GATE_TOOL="codex"
gate_read_input

case "${1:-}" in
  prompt) gate_prompt ;; # UserPromptSubmit
  finish) gate_finish ;; # Stop
esac

case "$GATE_RESULT" in
  block) printf '{"decision":"block","reason":"%s"}\n' "$GATE_MESSAGE" ;;
  warn) printf '{"systemMessage":"%s"}\n' "$GATE_MESSAGE" ;;
  *) printf '{}\n' ;;
esac

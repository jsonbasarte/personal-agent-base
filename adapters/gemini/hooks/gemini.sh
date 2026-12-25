#!/usr/bin/env bash
# Verify gate adapter for Gemini CLI. Usage: gemini.sh prompt|finish
. "$(dirname "${BASH_SOURCE[0]}")/verify-gate.sh"

GATE_TOOL="gemini"
gate_read_input

case "${1:-}" in
  prompt) gate_prompt ;; # BeforeAgent. Also fires for the retry after a block.
  finish) gate_finish ;; # AfterAgent
esac

case "$GATE_RESULT" in
  block) printf '{"decision":"deny","reason":"%s"}\n' "$GATE_MESSAGE" ;;
  warn) printf '{"systemMessage":"%s"}\n' "$GATE_MESSAGE" ;;
  *) printf '{}\n' ;;
esac

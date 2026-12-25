#!/usr/bin/env bash
# Verify gate adapter for Antigravity. Usage: antigravity.sh prompt|finish
. "$(dirname "${BASH_SOURCE[0]}")/verify-gate.sh"

GATE_TOOL="antigravity"
GATE_SESSION_FIELD="conversationId"
GATE_PROMPT_FIELD="lastUserInput"
# There is no prompt event. PreInvocation fires before every model call, so only the
# first call of a prompt records the fingerprint.
GATE_PROMPT_REPEATS=true
gate_read_input

# Hooks also run inside subagents. Only the main conversation is checked.
root="$(gate_field rootConversationId)"
case "$(gate_field terminationReason)" in
  # Never restart a turn that was canceled, failed, or ran out of budget. The turn stays
  # open, so its changes are checked at the next finish.
  USER_CANCELED | ERROR | MAX_*) ;;
  *)
    if [[ -z "$root" || "$root" == "$(gate_field conversationId)" ]]; then
      case "${1:-}" in
        prompt) gate_prompt ;; # PreInvocation
        finish) gate_finish ;; # Stop
      esac
    fi
    ;;
esac

# Stop has no field for a message to the user, so the warning goes to the hook log.
# The last retry already told the agent to report the failure to the user.
if [[ "$GATE_RESULT" == warn ]]; then
  printf '%s\n' "$GATE_MESSAGE" >&2
fi

if [[ "$GATE_RESULT" == block ]]; then
  printf '{"decision":"continue","reason":"%s"}\n' "$GATE_MESSAGE"
elif [[ "${1:-}" == finish ]]; then
  printf '{"decision":"stop"}\n'
else
  printf '{}\n'
fi

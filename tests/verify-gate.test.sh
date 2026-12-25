#!/usr/bin/env bash
# Runs every verify gate adapter with sample hook input in temporary projects.
# Usage: tests/verify-gate.test.sh [claude|codex|gemini|antigravity ...]
# Python 3 is used to check the JSON output. The gate itself does not need it.
set -u

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
PASSED=0
FAILED=0

check() { # name, expected, actual
  if [[ "$2" == "$3" ]]; then
    PASSED=$((PASSED + 1))
  else
    FAILED=$((FAILED + 1))
    printf 'FAIL [%s] %s\n  expected: %s\n  actual:   %s\n' "$TOOL" "$1" "$2" "$3"
  fi
}

contains() { # name, text, part
  if [[ "$2" == *"$3"* ]]; then check "$1" yes yes; else check "$1" "text with: $3" "$2"; fi
}

# Reads the hook output the way each tool documents it: allow, warn, block, or invalid.
result() {
  python3 -c '
import json, sys
tool, text = sys.argv[1], sys.argv[2]
try:
    data = json.loads(text)
except ValueError:
    print("invalid: " + text); sys.exit()
stop = {"claude": "block", "codex": "block", "gemini": "deny", "antigravity": "continue"}[tool]
if data.get("decision") == stop:
    print("block" if data.get("reason") else "invalid: no reason")
elif data.get("systemMessage"):
    print("warn")
else:
    print("allow")
' "$TOOL" "$1"
}

json_text() { python3 -c 'import json, sys; print(json.dumps(sys.argv[1]))' "$1"; }

SESSION="session-1"
CWD=""
EXTRA=""

payload() { # event, prompt
  local prompt
  prompt="$(json_text "$2")"
  if [[ "$TOOL" == antigravity ]]; then
    printf '{"hookEventName":"%s","conversationId":"%s","rootConversationId":"%s","cwd":"%s","workspacePaths":["%s"],"lastUserInput":%s%s}' \
      "$1" "$SESSION" "${ROOT_SESSION:-$SESSION}" "$CWD" "$CWD" "$prompt" "$EXTRA"
  else
    printf '{"session_id":"%s","cwd":"%s","hook_event_name":"%s","prompt":%s,"last_assistant_message":"I set \\"session_id\\":\\"fake\\" {}"%s}' \
      "$SESSION" "$CWD" "$1" "$prompt" "$EXTRA"
  fi
}

LAST_PROMPT="Do the task"
prompt() {
  LAST_PROMPT="${1:-Do the task}"
  OUT="$(payload prompt "$LAST_PROMPT" | bash "$PROJECT/.agents/hooks/$TOOL.sh" prompt 2>"$WORK/stderr")"
  CODE=$?
}
finish() {
  OUT="$(payload finish "$LAST_PROMPT" | bash "$PROJECT/.agents/hooks/$TOOL.sh" finish 2>"$WORK/stderr")"
  CODE=$?
}

verify_with() { printf '#!/usr/bin/env bash\necho run >> "%s/runs"\n%s\n' "$WORK" "$1" > "$PROJECT/.agents/verify.sh"; }
runs() { if [[ -f "$WORK/runs" ]]; then wc -l < "$WORK/runs" | tr -d ' '; else echo 0; fi; }

new_project() { # git|plain
  PROJECT="$WORK/$TOOL project $((++COUNT))"
  CWD="$PROJECT"
  EXTRA=""
  rm -f "$WORK/runs"
  mkdir -p "$PROJECT/.agents/hooks"
  cp "$REPO/hooks/verify-gate.sh" "$REPO/adapters/$TOOL/hooks/$TOOL.sh" "$PROJECT/.agents/hooks/"
  echo one > "$PROJECT/file.txt"
  if [[ "$1" == git ]]; then
    git -C "$PROJECT" init -q
    commit
  fi
}
commit() {
  git -C "$PROJECT" add -A
  git -C "$PROJECT" -c user.name=t -c user.email=t@example.invalid -c commit.gpgsign=false commit -qm change
}

test_tool() {
  TOOL="$1"
  COUNT=0

  new_project git
  prompt
  echo two > "$PROJECT/file.txt"
  finish
  check "not configured: allows the finish" "allow 0" "$(result "$OUT") $CODE"
  check "not configured: writes no state" no "$([[ -e "$PROJECT/.agents/hooks/state" ]] && echo yes || echo no)"

  new_project git
  verify_with 'exit 1'
  prompt
  check "prompt: output is valid and does not block" "allow 0" "$(result "$OUT") $CODE"
  finish
  check "allow: no changes" "allow 0" "$(result "$OUT") $CODE"
  check "allow: no changes does not run verify.sh" 0 "$(runs)"
  check "state is hidden from Git" "" "$(git -C "$PROJECT" status --porcelain | grep state)"

  new_project git
  verify_with 'exit 0'
  prompt
  echo two > "$PROJECT/file.txt"
  finish
  check "allow: changed and passing" "allow 0" "$(result "$OUT") $CODE"
  check "allow: verify.sh ran once" 1 "$(runs)"

  # Retry limit: two blocks, then a warning, with a fresh limit for the next prompt.
  new_project git
  verify_with 'printf "\033[31mbad\033[0m \"quoted\" \\\\ back\ttab \342\234\223\n"; exit 3'
  prompt
  echo two > "$PROJECT/file.txt"
  finish
  check "block: first failure" "block 0" "$(result "$OUT") $CODE"
  contains "block: reason has the exit code" "$OUT" "exit code 3"
  contains "block: reason has the output" "$OUT" 'bad \"quoted\" \\ back\ttab'
  prompt "[verify-gate] The work is not finished: retry"
  LAST_PROMPT="Do the task"
  finish
  check "block: second failure, retry prompt does not reset the limit" "block 0" "$(result "$OUT") $CODE"
  contains "block: second reason says it is the last retry" "$OUT" "last retry"
  finish
  if [[ "$TOOL" == antigravity ]]; then
    check "limit: allows the finish" "allow 0" "$(result "$OUT") $CODE"
    contains "limit: warns in the hook log" "$(cat "$WORK/stderr")" "STILL FAILING"
  else
    check "limit: allows the finish with a warning" "warn 0" "$(result "$OUT") $CODE"
    contains "limit: warning is clear" "$OUT" "STILL FAILING"
  fi
  prompt "Another task"
  finish
  check "limit: next prompt without changes is allowed" "allow 0" "$(result "$OUT") $CODE"
  prompt "Third task"
  echo three > "$PROJECT/file.txt"
  finish
  check "limit: next prompt can block again" "block 0" "$(result "$OUT") $CODE"
  verify_with 'exit 0'
  finish
  check "allow: fixed after a block" "allow 0" "$(result "$OUT") $CODE"

  # What counts as a change.
  new_project git
  verify_with 'exit 1'
  prompt
  echo new > "$PROJECT/new file.txt"
  finish
  check "change: new untracked file" "block 0" "$(result "$OUT") $CODE"
  rm "$PROJECT/new file.txt"
  finish
  check "change: undone" "allow 0" "$(result "$OUT") $CODE"
  prompt
  echo six > "$PROJECT/file.txt"
  commit
  finish
  check "change: already committed" "block 0" "$(result "$OUT") $CODE"
  new_project git
  verify_with 'exit 1'
  echo dirty > "$PROJECT/file.txt"
  prompt
  commit
  finish
  check "change: committing existing work only" "allow 0" "$(result "$OUT") $CODE"
  prompt
  printf 'xxxxx\n' > "$PROJECT/file.txt"
  finish
  check "change: same size, right after a commit" "block 0" "$(result "$OUT") $CODE"
  check "repository index is untouched" " M file.txt" "$(git -C "$PROJECT" status --porcelain -- file.txt)"

  new_project git
  verify_with 'exit 1'
  prompt
  echo two > "$PROJECT/file.txt"
  prompt "Sent after an interrupted turn"
  finish
  check "interrupted turn: its changes are still checked" "block 0" "$(result "$OUT") $CODE"

  new_project git
  verify_with 'exit 1'
  prompt
  echo two > "$PROJECT/file.txt"
  SESSION="session-2"
  finish
  check "no recorded prompt: runs the check" "block 0" "$(result "$OUT") $CODE"
  SESSION="session-1"

  new_project plain
  verify_with 'exit 1'
  prompt
  finish
  check "no Git: runs the check on every finish" "block 0" "$(result "$OUT") $CODE"

  # Timeouts, nested agents, read-only state.
  new_project git
  verify_with 'sleep 30'
  prompt
  echo two > "$PROJECT/file.txt"
  SECONDS=0
  export VERIFY_GATE_TIMEOUT=1
  finish
  unset VERIFY_GATE_TIMEOUT
  check "timeout: counts as a failure" "block 0" "$(result "$OUT") $CODE"
  contains "timeout: reason" "$OUT" "stopped after 1 seconds"
  check "timeout: returns quickly" yes "$([[ $SECONDS -lt 10 ]] && echo yes || echo "$SECONDS seconds")"
  export VERIFY_GATE_RUNNING=1
  finish
  unset VERIFY_GATE_RUNNING
  check "agent started by verify.sh: not checked again" "allow 0" "$(result "$OUT") $CODE"

  new_project git
  verify_with 'exit 1'
  : > "$PROJECT/.agents/hooks/state"
  finish
  check "state cannot be saved: allows instead of looping" "$([[ "$TOOL" == antigravity ]] && echo allow || echo warn) 0" "$(result "$OUT") $CODE"
  contains "state cannot be saved: warns" "$OUT$(cat "$WORK/stderr")" "could not be saved"

  "test_$TOOL"
}

test_claude() {
  new_project git
  verify_with 'exit 1'
  prompt
  echo two > "$PROJECT/file.txt"
  EXTRA=',"background_tasks":[{"id":"a","type":"subagent","status":"running"}]'
  finish
  check "subagent running: waits" "allow 0" "$(result "$OUT") $CODE"
  EXTRA=""
  prompt "<task-notification> done"
  finish
  check "subagent done: its changes are checked" "block 0" "$(result "$OUT") $CODE"
  finish
  prompt "<task-notification> another"
  finish
  check "subagent report does not reset the limit" "warn 0" "$(result "$OUT") $CODE"
  prompt "New task"
  echo three > "$PROJECT/file.txt"
  EXTRA=',"background_tasks":[{"id":"a","type":"shell","status":"running","description":"\"type\":\"subagent\""}]'
  finish
  check "background shell: does not skip the check" "block 0" "$(result "$OUT") $CODE"
}

test_codex() { subagent_prompt; }
test_gemini() { :; }

subagent_prompt() {
  new_project git
  verify_with 'exit 1'
  prompt
  echo two > "$PROJECT/file.txt"
  finish
  EXTRA=',"agent_id":"sub-1"'
  prompt "Subagent task"
  EXTRA=""
  finish
  finish
  check "subagent prompt does not reset the limit" "warn 0" "$(result "$OUT") $CODE"
}

test_antigravity() {
  new_project git
  verify_with 'exit 1'
  prompt
  echo two > "$PROJECT/file.txt"
  prompt
  finish
  check "repeated model calls keep the first fingerprint" "block 0" "$(result "$OUT") $CODE"
  prompt
  EXTRA=',"terminationReason":"USER_CANCELED"'
  finish
  EXTRA=""
  check "canceled turn is not restarted" "allow 0" "$(result "$OUT") $CODE"
  prompt "Next task"
  finish
  check "canceled turn: its changes are still checked" "block 0" "$(result "$OUT") $CODE"
  ROOT_SESSION="parent"
  SESSION="child"
  prompt "Subagent task"
  finish
  ROOT_SESSION=""
  SESSION="session-1"
  check "subagent finish is not checked" "allow 0" "$(result "$OUT") $CODE"
}

if [[ $# -eq 0 ]]; then
  set -- claude codex gemini antigravity
fi
for tool in "$@"; do
  before=$FAILED
  test_tool "$tool"
  [[ $FAILED -ne $before ]] || echo "ok: $tool"
done
echo "$PASSED passed, $FAILED failed"
[[ $FAILED -eq 0 ]]

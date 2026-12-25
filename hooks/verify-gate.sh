#!/usr/bin/env bash
# Verify gate: shared logic for every tool. Adapters source this file and only
# translate its result into the hook format of their tool.
#
# When a prompt starts, gate_prompt records a fingerprint of the project files.
# When the agent finishes, gate_finish runs .agents/verify.sh if the files changed
# and sets:
#   GATE_RESULT   allow, block, or warn (allow, but the check is still failing)
#   GATE_MESSAGE  text for block and warn, already escaped for a JSON string
#
# Works with Bash 3.2 and standard Unix tools. Git is optional: without it there is
# no fingerprint, so the check runs on every finish.

GATE_MAX_BLOCKS=2
# Must stay below the timeout in the hook settings, or the tool stops the hook first
# and lets the agent finish.
GATE_TIMEOUT="${VERIFY_GATE_TIMEOUT:-540}"
# Starts every block message, so a retry is not mistaken for a new user prompt.
GATE_MARKER="[verify-gate]"

GATE_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# Adapters override these.
GATE_TOOL="unknown"
GATE_SESSION_FIELD="session_id"
GATE_PROMPT_FIELD="prompt"
GATE_PROMPT_REPEATS=false    # true when the prompt event fires more than once per prompt
GATE_INTERNAL_PROMPT=""      # start of prompts that the tool sends itself

GATE_INPUT=""
GATE_RESULT="allow"
GATE_MESSAGE=""

# Prints the raw value of a JSON string field. Quotes inside JSON strings are always
# escaped, so text written by a user or model cannot imitate a field.
gate_field() {
  printf '%s' "$GATE_INPUT" | tr '\n\r' '  ' |
    LC_ALL=C grep -oE "\"$1\"[[:space:]]*:[[:space:]]*\"([^\"\\\\]|\\\\.)*\"" | head -n 1 |
    LC_ALL=C sed -E 's/^"[^"]*"[[:space:]]*:[[:space:]]*"//; s/"$//'
}

gate_read_input() {
  local cwd top session

  GATE_INPUT="$(cat)"

  # Follow the agent into another worktree of the project, if it moved to one.
  GATE_ROOT="$GATE_HOME"
  cwd="$(gate_field cwd)"
  if [[ -n "$cwd" && -d "$cwd" ]]; then
    top="$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null)"
    if [[ -n "$top" && -f "$top/.agents/hooks/verify-gate.sh" ]]; then
      GATE_ROOT="$top"
    fi
  fi
  GATE_VERIFY="$GATE_ROOT/.agents/verify.sh"

  session="$(gate_field "$GATE_SESSION_FIELD" | tr -cd 'A-Za-z0-9_-' | cut -c 1-100)"
  GATE_STATE_DIR="$GATE_HOME/.agents/hooks/state"
  GATE_STATE="$GATE_STATE_DIR/$GATE_TOOL-${session:-default}"
}

# Skips projects without a check, subagents, and agents started by verify.sh itself.
gate_is_active() {
  [[ -z "${VERIFY_GATE_RUNNING:-}" && -f "$GATE_VERIFY" && -z "$(gate_field agent_id)" ]]
}

# Hashes the content of all tracked and untracked files that Git does not ignore.
# Uses a temporary index and object store, so the repository is not touched.
gate_fingerprint() {
  local tmp index objects

  index="$(git -C "$GATE_ROOT" rev-parse --git-path index 2>/dev/null)" || return 0
  objects="$(git -C "$GATE_ROOT" rev-parse --git-path objects 2>/dev/null)" || return 0
  tmp="$(mktemp -d 2>/dev/null)" || return 0
  mkdir "$tmp/objects"

  (
    cd "$GATE_ROOT" || exit
    objects="$(cd "$objects" && pwd)" || exit
    # -p keeps the time that Git uses to spot files edited in the same second.
    [[ ! -f "$index" ]] || cp -p "$index" "$tmp/index" || exit
    export GIT_INDEX_FILE="$tmp/index" GIT_OBJECT_DIRECTORY="$tmp/objects"
    export GIT_ALTERNATE_OBJECT_DIRECTORIES="$objects"
    git add -A -- . && git ls-files -s -- . | git hash-object --stdin
  ) 2>/dev/null
  rm -rf "$tmp"
}

# State: open or closed turn, blocks used, fingerprint, and prompt key.
gate_load() {
  GATE_TURN="none" GATE_BLOCKS=0 GATE_BASELINE="" GATE_KEY=""
  if [[ -f "$GATE_STATE" ]]; then
    {
      read -r GATE_TURN
      read -r GATE_BLOCKS
      read -r GATE_BASELINE
      read -r GATE_KEY
    } < "$GATE_STATE"
  fi
  [[ "$GATE_BLOCKS" =~ ^[0-9]+$ ]] || GATE_BLOCKS=0
}

gate_save() {
  mkdir -p "$GATE_STATE_DIR" 2>/dev/null || return 1
  [[ -f "$GATE_STATE_DIR/.gitignore" ]] || printf '*\n' > "$GATE_STATE_DIR/.gitignore" || return 1
  printf '%s\n' "$GATE_TURN" "$GATE_BLOCKS" "$GATE_BASELINE" "$GATE_KEY" > "$GATE_STATE"
} 2>/dev/null

gate_prompt() {
  local prompt key=""

  gate_is_active || return 0
  gate_load
  prompt="$(gate_field "$GATE_PROMPT_FIELD")"

  # A retry caused by this gate belongs to the same user prompt.
  if [[ "${prompt:0:300}" == *"$GATE_MARKER"* ]]; then
    return 0
  fi
  if [[ "$GATE_PROMPT_REPEATS" == true ]]; then
    key="$(printf '%s' "$prompt" | cksum | tr ' ' '-')"
    if [[ "$GATE_TURN" == open && "$key" == "$GATE_KEY" ]]; then
      return 0
    fi
  fi

  # Only a user prompt resets the retry limit.
  if [[ -z "$GATE_INTERNAL_PROMPT" || "$prompt" != "$GATE_INTERNAL_PROMPT"* ]]; then
    GATE_BLOCKS=0
  fi
  # A turn that is still open was interrupted or paused, so its changes were never
  # checked. Keep the older fingerprint to have them checked at the next finish.
  if [[ "$GATE_TURN" != open ]]; then
    GATE_BASELINE="$(gate_fingerprint)"
  fi
  GATE_TURN="open"
  GATE_KEY="$key"
  gate_save
  find "$GATE_STATE_DIR" -type f ! -name .gitignore -mtime +7 -exec rm -f {} + 2>/dev/null
  return 0
}

# Runs verify.sh in its own process group so that a timeout stops everything it started.
gate_run_verify() {
  local output="$1" pid watchdog status

  set -m
  (
    cd "$GATE_ROOT" || exit 1
    export VERIFY_GATE_RUNNING=1
    if [[ -x "$GATE_VERIFY" ]]; then exec "$GATE_VERIFY"; else exec bash "$GATE_VERIFY"; fi
  ) > "$output" 2>&1 < /dev/null &
  pid=$!
  (
    sleep "$GATE_TIMEOUT"
    : > "$output.timeout"
    kill -TERM -- "-$pid"
    sleep 5
    kill -KILL -- "-$pid"
  ) > /dev/null 2>&1 < /dev/null &
  watchdog=$!
  set +m

  trap 'kill -TERM -- "-$pid" "-$watchdog"; exit 0' INT TERM HUP
  wait "$pid"
  status=$?
  trap - INT TERM HUP
  kill -TERM -- "-$watchdog"
  wait "$watchdog"
  return "$status"
} 2>/dev/null

# Escapes text for a JSON string. Drops color codes, control characters, and non-ASCII
# bytes, so the result is valid JSON whatever verify.sh printed.
gate_escape() {
  LC_ALL=C sed -E $'s/\033\\[[0-9;?]*[A-Za-z]//g' | LC_ALL=C tr -cd '\11\12\40-\176' |
    LC_ALL=C awk '{ gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); gsub(/\t/, "\\t"); printf "%s%s", (NR > 1 ? "\\n" : ""), $0 }'
}

gate_finish() {
  local now output status problem next

  GATE_RESULT="allow"
  GATE_MESSAGE=""
  gate_is_active || return 0
  gate_load

  # The last turn was closed and no prompt was recorded since, so this is a new prompt.
  if [[ "$GATE_TURN" == closed ]]; then
    GATE_BLOCKS=0
  fi

  now="$(gate_fingerprint)"
  if [[ -n "$now" && "$now" == "$GATE_BASELINE" ]]; then
    GATE_TURN="closed"
    gate_save
    return 0
  fi

  output="$(mktemp 2>/dev/null)"
  if [[ -z "$output" ]]; then
    GATE_RESULT="warn"
    GATE_MESSAGE="Verify gate: could not create a temporary file, so .agents/verify.sh did not run."
    return 0
  fi
  gate_run_verify "$output"
  status=$?
  problem="failed with exit code $status"
  if [[ -f "$output.timeout" ]]; then
    problem="was stopped after $GATE_TIMEOUT seconds"
    [[ "$status" -ne 0 ]] || status=1
  fi

  if [[ "$status" -eq 0 ]]; then
    GATE_TURN="closed"
    GATE_BASELINE="$(gate_fingerprint)"
    gate_save
  elif [[ "$GATE_BLOCKS" -ge "$GATE_MAX_BLOCKS" ]]; then
    GATE_TURN="closed"
    gate_save
    GATE_RESULT="warn"
    GATE_MESSAGE="WARNING: the project check is STILL FAILING. .agents/verify.sh $problem after $GATE_MAX_BLOCKS retries. The agent was allowed to finish, but this work is not verified."
  else
    GATE_TURN="open"
    GATE_BLOCKS=$((GATE_BLOCKS + 1))
    if gate_save; then
      next="Fix the cause, then finish again."
      if [[ "$GATE_BLOCKS" -eq "$GATE_MAX_BLOCKS" ]]; then
        next="$next This is the last retry. If you cannot fix it, tell the user clearly that the check is still failing and why."
      fi
      GATE_RESULT="block"
      GATE_MESSAGE="$(
        {
          printf '%s The work is not finished: .agents/verify.sh %s (retry %s of %s). ' "$GATE_MARKER" "$problem" "$GATE_BLOCKS" "$GATE_MAX_BLOCKS"
          printf '%s Do not change verify.sh, the hooks, or valid tests to make it pass.\n\nEnd of the output:\n' "$next"
          tail -n 60 "$output" | tail -c 4000
        } | gate_escape
      )"
    else
      # Without a saved count the limit cannot be enforced, so do not risk a loop.
      GATE_RESULT="warn"
      GATE_MESSAGE="WARNING: the project check is FAILING. .agents/verify.sh $problem, and the retry count could not be saved in .agents/hooks/state, so the agent was allowed to finish."
    fi
  fi
  rm -f "$output" "$output.timeout"
  return 0
}

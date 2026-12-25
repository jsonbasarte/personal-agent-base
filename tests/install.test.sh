#!/usr/bin/env bash
# Checks what the installers write for each --tools option, and that existing files are kept.
# Also tests install.ps1 when PowerShell is available. Set PWSH to its path if it is not on PATH.
set -u

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PWSH="${PWSH:-$(command -v pwsh || true)}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
PASSED=0
FAILED=0

check() { # name, expected, actual
  if [[ "$2" == "$3" ]]; then
    PASSED=$((PASSED + 1))
  else
    FAILED=$((FAILED + 1))
    printf 'FAIL [%s] %s\n  expected: %s\n  actual:   %s\n' "$INSTALLER" "$1" "$2" "$3"
  fi
}

install() { # target, tools
  if [[ "$INSTALLER" == sh ]]; then
    "$REPO/scripts/install.sh" "$1" --tools "$2" --stacks none < /dev/null 2>&1
  else
    "$PWSH" -NoProfile -File "$REPO/scripts/install.ps1" -TargetPath "$1" -Tools "$2" -Stacks none 2>&1
  fi
}

hook_files() {
  (cd "$1" && find .agents/hooks .agents/hooks.json .codex .claude/settings.json .gemini/settings.json -type f 2>/dev/null | sort | tr '\n' ' ')
}

SHARED=".agents/hooks/verify-gate.sh"

test_installer() {
  INSTALLER="$1"
  local root="$WORK/$1" out file

  mkdir -p "$root"/{codex,claude,gemini,all,own}
  for tool in codex claude gemini all; do install "$root/$tool" "$tool" > /dev/null; done
  check "codex installs only its own hooks" ".agents/hooks/codex.sh $SHARED .codex/hooks.json " "$(hook_files "$root/codex")"
  check "claude installs only its own hooks" ".agents/hooks/claude.sh $SHARED .claude/settings.json " "$(hook_files "$root/claude")"
  check "gemini installs Gemini CLI and Antigravity hooks" \
    ".agents/hooks.json .agents/hooks/antigravity.sh .agents/hooks/gemini.sh $SHARED .gemini/settings.json " "$(hook_files "$root/gemini")"
  check "all installs every hook" 9 "$(hook_files "$root/all" | wc -w | tr -d ' ')"
  check "verify.sh is not created" no "$([[ -e "$root/all/.agents/verify.sh" ]] && echo yes || echo no)"
  check "a second run changes nothing and asks for no merge" 0 "$(install "$root/all" all | grep -c 'Merge\|Kept')"

  mkdir -p "$root/own"/{.agents/hooks,.codex,.claude,.gemini}
  for file in .agents/hooks.json .codex/hooks.json .claude/settings.json .gemini/settings.json .agents/hooks/verify-gate.sh .agents/hooks/claude.sh .agents/verify.sh; do
    echo '{"mine": true}' > "$root/own/$file"
  done
  out="$(install "$root/own" all)"
  for file in .agents/hooks.json .codex/hooks.json .claude/settings.json .gemini/settings.json .agents/hooks/verify-gate.sh .agents/hooks/claude.sh .agents/verify.sh; do
    check "keeps existing $file" '{"mine": true}' "$(cat "$root/own/$file")"
  done
  check "prints what to merge for each settings file" 4 "$(grep -c 'Merge this into it' <<< "$out")"
  check "prints the hook commands to merge" 8 "$(grep -c '"command": "bash' <<< "$out")"
  check "reports kept hook scripts" 5 "$(grep -c 'Kept your existing .agents/hooks/' <<< "$out")"
}

test_installer sh
if [[ -n "$PWSH" ]]; then
  test_installer ps1
  check "both installers write the same files" "" "$(diff -r "$WORK/sh" "$WORK/ps1")"
else
  echo "skipped install.ps1: PowerShell not found"
fi
echo "$PASSED passed, $FAILED failed"
[[ $FAILED -eq 0 ]]

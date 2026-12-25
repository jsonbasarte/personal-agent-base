#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

TARGET_PATH=""
STACKS_ARG=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --stacks)
      STACKS_ARG="${2:-}"
      shift 2
      ;;
    *)
      if [[ -z "${TARGET_PATH}" ]]; then
        TARGET_PATH="$1"
        shift
      else
        echo "Unexpected argument: $1" >&2
        exit 1
      fi
      ;;
  esac
done

TARGET_PATH="${TARGET_PATH:-$(pwd)}"

if [[ ! -d "${TARGET_PATH}" ]]; then
  echo "Target path does not exist: ${TARGET_PATH}" >&2
  exit 1
fi

detect_stacks() {
  local target="$1"
  local detected=()

  if find "$target" -maxdepth 3 \( -name "*.sln" -o -name "*.csproj" -o -name "Directory.Build.props" -o -name "Directory.Build.targets" \) | grep -q .; then
    detected+=("dotnet")
  fi

  if [[ -f "$target/package.json" ]] && grep -Eq '"(react|next)"' "$target/package.json"; then
    detected+=("react")
  elif find "$target" -maxdepth 2 \( -name "next.config.js" -o -name "next.config.mjs" -o -name "next.config.ts" -o -name "vite.config.ts" -o -name "vite.config.js" \) | grep -q .; then
    detected+=("react")
  fi

  if [[ -f "$target/nest-cli.json" ]]; then
    detected+=("nestjs")
  elif [[ -f "$target/package.json" ]] && grep -Eq '"@nestjs/' "$target/package.json"; then
    detected+=("nestjs")
  fi

  # The ${arr[@]+...} form keeps an empty array safe under "set -u" on Bash 3.2 (macOS).
  printf '%s\n' ${detected[@]+"${detected[@]}"} | awk 'NF && !seen[$0]++'
}

normalize_stacks() {
  local raw="$1"
  if [[ -z "$raw" || "$raw" == "none" ]]; then
    return 0
  fi

  echo "$raw" | tr ',' '\n' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | awk 'NF && !seen[$0]++'
}

prompt_for_stacks() {
  local detected="$1"
  local default_display
  if [[ -n "$detected" ]]; then
    default_display="$(echo "$detected" | tr '\n' ',' | sed 's/,$//')"
  else
    default_display="none"
  fi

  if [[ -t 0 ]]; then
    read -r -p "Detected stack packs [${default_display}]. Press Enter to accept, type comma-separated packs, or 'none': " response
    if [[ -z "$response" ]]; then
      printf '%s\n' "$detected"
    else
      normalize_stacks "$response"
    fi
  else
    printf '%s\n' "$detected"
  fi
}

if [[ -n "${STACKS_ARG}" ]]; then
  SELECTED_STACKS="$(normalize_stacks "${STACKS_ARG}")"
else
  DETECTED_STACKS="$(detect_stacks "${TARGET_PATH}")"
  SELECTED_STACKS="$(prompt_for_stacks "${DETECTED_STACKS}")"
fi

mkdir -p "${TARGET_PATH}/.codex/agents"
mkdir -p "${TARGET_PATH}/.codex/checklists"
mkdir -p "${TARGET_PATH}/.codex/skills"

cp "${REPO_DIR}/agents/"*.md "${TARGET_PATH}/.codex/agents/"
cp "${REPO_DIR}/checklists/"*.md "${TARGET_PATH}/.codex/checklists/"

BASE_SKILLS=(
  base-lead
  base-codebase-understanding
  base-debugger
  base-frontend-builder
  base-backend-builder
  base-code-reviewer
  base-security-auditor
)

for skill in "${BASE_SKILLS[@]}"; do
  cp -R "${REPO_DIR}/skills/${skill}" "${TARGET_PATH}/.codex/skills/"
done

while IFS= read -r stack; do
  case "$stack" in
    dotnet|react|nestjs)
      cp -R "${REPO_DIR}/skills/stack-${stack}" "${TARGET_PATH}/.codex/skills/"
      ;;
    "")
      ;;
    *)
      echo "Ignoring unknown stack pack: ${stack}" >&2
      ;;
  esac
done <<< "${SELECTED_STACKS}"

if [[ -f "${TARGET_PATH}/AGENTS.md" ]]; then
  cp "${REPO_DIR}/templates/AGENTS.md" "${TARGET_PATH}/AGENTS.personal-agent-base.md"
  echo "Existing AGENTS.md found. Wrote AGENTS.personal-agent-base.md instead."
  echo "Merge it into AGENTS.md so requests go to the Lead agent."
else
  cp "${REPO_DIR}/templates/AGENTS.md" "${TARGET_PATH}/AGENTS.md"
  echo "Wrote AGENTS.md."
fi

# Files from earlier versions are reported, not deleted, because they may have local edits.
RETIRED_PATHS=(
  agents/team-orchestrator.md
  agents/builder.md
  checklists/builder.md
  skills/base-agent-team
  skills/base-builder
)

for retired in "${RETIRED_PATHS[@]}"; do
  if [[ -e "${TARGET_PATH}/.codex/${retired}" ]]; then
    echo "Retired file from an earlier version, safe to remove if unmodified: .codex/${retired}"
  fi
done

# Stack packs from earlier runs are reported, not deleted, because they may have local edits.
for stack in dotnet react nestjs; do
  if [[ -d "${TARGET_PATH}/.codex/skills/stack-${stack}" ]] && ! grep -qx "${stack}" <<< "${SELECTED_STACKS}"; then
    echo "Stack pack from an earlier install was not selected and is still present: .codex/skills/stack-${stack}"
  fi
done

STACK_SUMMARY="$(echo "${SELECTED_STACKS}" | tr '\n' ',' | sed 's/,$//')"
if [[ -z "${STACK_SUMMARY}" ]]; then
  STACK_SUMMARY="none"
fi

echo "Installed Personal Agent Base into ${TARGET_PATH}"
echo "Installed stack packs: ${STACK_SUMMARY}"

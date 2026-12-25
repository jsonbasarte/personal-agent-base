#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

TARGET_PATH=""
STACKS_ARG=""
TOOLS_ARG="all"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --stacks)
      STACKS_ARG="${2:-}"
      shift 2
      ;;
    --tools)
      TOOLS_ARG="${2:-}"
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

if [[ -z "${TOOLS_ARG}" || "${TOOLS_ARG}" == "all" ]]; then
  TOOLS_ARG="codex,claude,gemini"
fi

INSTALL_CODEX=false
INSTALL_CLAUDE=false
INSTALL_GEMINI=false
IFS=',' read -r -a REQUESTED_TOOLS <<< "${TOOLS_ARG// /}"
for tool in "${REQUESTED_TOOLS[@]}"; do
  case "$tool" in
    codex) INSTALL_CODEX=true ;;
    claude) INSTALL_CLAUDE=true ;;
    gemini) INSTALL_GEMINI=true ;;
    *)
      echo "Unknown tool: ${tool}. Use codex, claude, gemini, or all." >&2
      exit 1
      ;;
  esac
done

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

BASE_SKILLS=(
  base-lead
  base-codebase-understanding
  base-debugger
  base-frontend-builder
  base-backend-builder
  base-tester
  base-code-reviewer
  base-security-auditor
)

# Prompts and checklists are shared by every tool.
mkdir -p "${TARGET_PATH}/.agents/prompts" "${TARGET_PATH}/.agents/checklists"
cp "${REPO_DIR}/agents/"*.md "${TARGET_PATH}/.agents/prompts/"
cp "${REPO_DIR}/checklists/"*.md "${TARGET_PATH}/.agents/checklists/"

install_skills() {
  local skill_dir="$1"
  local skill stack
  mkdir -p "${TARGET_PATH}/${skill_dir}"

  for skill in "${BASE_SKILLS[@]}"; do
    cp -R "${REPO_DIR}/skills/${skill}" "${TARGET_PATH}/${skill_dir}/"
  done

  while IFS= read -r stack; do
    case "$stack" in
      dotnet|react|nestjs)
        cp -R "${REPO_DIR}/skills/stack-${stack}" "${TARGET_PATH}/${skill_dir}/"
        ;;
      "")
        ;;
      *)
        echo "Ignoring unknown stack pack: ${stack}" >&2
        ;;
    esac
  done <<< "${SELECTED_STACKS}"

  # Stack packs from earlier runs are reported, not deleted, because they may have local edits.
  for stack in dotnet react nestjs; do
    if [[ -d "${TARGET_PATH}/${skill_dir}/stack-${stack}" ]] && ! grep -qx "${stack}" <<< "${SELECTED_STACKS}"; then
      echo "Stack pack from an earlier install was not selected and is still present: ${skill_dir}/stack-${stack}"
    fi
  done
}

# Installs subagent files without overwriting a project's own agent of the same name.
install_agents() {
  local tool="$1"
  local agent_dir="$2"
  local source name target
  mkdir -p "${TARGET_PATH}/${agent_dir}"

  for source in "${REPO_DIR}/adapters/${tool}/agents/"*.md; do
    name="$(basename "$source")"
    target="${TARGET_PATH}/${agent_dir}/${name}"
    if [[ -e "$target" ]] && ! grep -qF ".agents/prompts/${name}" "$target"; then
      echo "Kept your existing ${agent_dir}/${name}. The Personal Agent Base version was not installed."
    else
      cp "$source" "$target"
    fi
  done
}

# Installs a small instruction file that imports AGENTS.md.
install_instructions() {
  local tool="$1"
  local file="$2"
  local target="${TARGET_PATH}/${file}"

  if [[ ! -e "$target" ]]; then
    cp "${REPO_DIR}/adapters/${tool}/${file}" "$target"
    echo "Wrote ${file}."
  elif [[ ! "$target" -ef "${TARGET_PATH}/AGENTS.md" ]] && ! grep -Eq '@(\./)?AGENTS\.md' "$target"; then
    echo "Existing ${file} found and left unchanged. Add this line to it: $(cat "${REPO_DIR}/adapters/${tool}/${file}")"
  fi
}

# Installs the verify gate for one tool without overwriting existing hooks or settings.
install_hooks() {
  local tool="$1"
  local config="$2"
  local config_source="${REPO_DIR}/adapters/${tool}/$(basename "$config")"
  local source name target
  mkdir -p "${TARGET_PATH}/.agents/hooks" "$(dirname "${TARGET_PATH}/${config}")"

  for source in "${REPO_DIR}/hooks/verify-gate.sh" "${REPO_DIR}/adapters/${tool}/hooks/${tool}.sh"; do
    name="$(basename "$source")"
    target="${TARGET_PATH}/.agents/hooks/${name}"
    if [[ ! -e "$target" ]]; then
      cp "$source" "$target"
    elif ! cmp -s "$source" "$target"; then
      echo "Kept your existing .agents/hooks/${name}, which differs from this version. To update it, merge changes from: ${source}"
    fi
  done

  if [[ ! -e "${TARGET_PATH}/${config}" ]]; then
    cp "$config_source" "${TARGET_PATH}/${config}"
    echo "Wrote ${config}."
  elif ! grep -qF ".agents/hooks/${tool}.sh" "${TARGET_PATH}/${config}"; then
    echo "Existing ${config} found and left unchanged. Merge this into it to turn on the verify gate:"
    sed 's/^/  /' "$config_source"
  fi
}

if [[ ! -e "${TARGET_PATH}/AGENTS.md" ]]; then
  cp "${REPO_DIR}/templates/AGENTS.md" "${TARGET_PATH}/AGENTS.md"
  echo "Wrote AGENTS.md."
elif ! cmp -s "${REPO_DIR}/templates/AGENTS.md" "${TARGET_PATH}/AGENTS.md"; then
  cp "${REPO_DIR}/templates/AGENTS.md" "${TARGET_PATH}/AGENTS.personal-agent-base.md"
  echo "Existing AGENTS.md found. Wrote AGENTS.personal-agent-base.md instead."
  echo "Merge it into AGENTS.md so requests go to the Lead agent."
fi

# Codex, Gemini CLI, and Antigravity all read .agents/skills. Claude Code reads .claude/skills.
if [[ "${INSTALL_CODEX}" == true || "${INSTALL_GEMINI}" == true ]]; then
  install_skills ".agents/skills"
fi

if [[ "${INSTALL_CODEX}" == true ]]; then
  install_hooks codex .codex/hooks.json
fi

if [[ "${INSTALL_CLAUDE}" == true ]]; then
  install_skills ".claude/skills"
  install_agents claude ".claude/agents"
  install_instructions claude CLAUDE.md
  install_hooks claude .claude/settings.json
fi

# Antigravity is the current Google client for many accounts, so "gemini" covers both.
if [[ "${INSTALL_GEMINI}" == true ]]; then
  install_agents gemini ".gemini/agents"
  install_agents antigravity ".agents/agents"
  install_instructions gemini GEMINI.md
  install_hooks gemini .gemini/settings.json
  install_hooks antigravity .agents/hooks.json
fi

cp "${REPO_DIR}/templates/verify.sh.example" "${TARGET_PATH}/.agents/verify.sh.example"
if [[ ! -e "${TARGET_PATH}/.agents/verify.sh" ]]; then
  echo "The verify gate is off until you copy .agents/verify.sh.example to .agents/verify.sh and add your checks."
fi

# Earlier versions installed into .codex. Those files are reported, not deleted, because they may have local edits.
RETIRED_FOUND=()
for name in team-orchestrator builder lead codebase-understanding debugger frontend-builder backend-builder code-reviewer security-auditor; do
  if [[ -e "${TARGET_PATH}/.codex/agents/${name}.md" ]]; then
    RETIRED_FOUND+=(".codex/agents/${name}.md")
  fi
done
for name in builder lead codebase-understanding debugger frontend-builder backend-builder code-review security-audit; do
  if [[ -e "${TARGET_PATH}/.codex/checklists/${name}.md" ]]; then
    RETIRED_FOUND+=(".codex/checklists/${name}.md")
  fi
done
for name in base-agent-team base-builder base-lead base-codebase-understanding base-debugger base-frontend-builder base-backend-builder base-code-reviewer base-security-auditor stack-dotnet stack-react stack-nestjs; do
  if [[ -e "${TARGET_PATH}/.codex/skills/${name}" ]]; then
    RETIRED_FOUND+=(".codex/skills/${name}")
  fi
done
if [[ ${#RETIRED_FOUND[@]} -gt 0 ]]; then
  echo "Files from an earlier version are no longer used. Remove them if you have not edited them:"
  printf '  %s\n' "${RETIRED_FOUND[@]}"
fi

STACK_SUMMARY="$(echo "${SELECTED_STACKS}" | tr '\n' ',' | sed 's/,$//')"
if [[ -z "${STACK_SUMMARY}" ]]; then
  STACK_SUMMARY="none"
fi

echo "Installed Personal Agent Base into ${TARGET_PATH}"
echo "Installed for tools: ${TOOLS_ARG}"
echo "Installed stack packs: ${STACK_SUMMARY}"

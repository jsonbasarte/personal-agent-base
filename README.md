# Personal Agent Base

Reusable agent prompts and stack-aware skills for installing a personal base setup into any software project.

This repository is built around four universal agents:

- `Codebase Understanding`: explain unfamiliar code, architecture, and request flow.
- `Code Reviewer`: find bugs, logic errors, unhandled edge cases, and risky changes.
- `Debugger`: trace failures, isolate root causes, and recommend targeted fixes.
- `Builder`: implement features, refactors, tests, and setup tasks with minimal safe changes.

The core agents stay project-agnostic. Stack-specific guidance is installed as optional skill packs so the same base works across `.NET/C#`, `React`, `Next.js`, `NestJS`, and future stacks without bloating every prompt.

## Contents

- [`agents/team-orchestrator.md`](agents/team-orchestrator.md): routes work across the four roles.
- [`agents/codebase-understanding.md`](agents/codebase-understanding.md): explains unfamiliar systems and traces behavior.
- [`agents/code-reviewer.md`](agents/code-reviewer.md): reviews code for defects, regressions, and risk.
- [`agents/debugger.md`](agents/debugger.md): diagnoses failures and validates root cause.
- [`agents/builder.md`](agents/builder.md): implements features, fixes, refactors, and setup tasks.
- [`checklists/codebase-understanding.md`](checklists/codebase-understanding.md): code reading and architecture checklist.
- [`checklists/code-review.md`](checklists/code-review.md): review and edge-case checklist.
- [`checklists/debugger.md`](checklists/debugger.md): debugging and root-cause checklist.
- [`checklists/builder.md`](checklists/builder.md): implementation and verification checklist.
- [`skills/base-agent-team/SKILL.md`](skills/base-agent-team/SKILL.md): orchestrated workflow across roles.
- [`skills/base-codebase-understanding/SKILL.md`](skills/base-codebase-understanding/SKILL.md): unfamiliar codebase reading standards.
- [`skills/base-code-reviewer/SKILL.md`](skills/base-code-reviewer/SKILL.md): review standards for correctness and risk.
- [`skills/base-debugger/SKILL.md`](skills/base-debugger/SKILL.md): debugging and diagnosis standards.
- [`skills/base-builder/SKILL.md`](skills/base-builder/SKILL.md): implementation standards.
- [`skills/stack-dotnet/SKILL.md`](skills/stack-dotnet/SKILL.md): optional `.NET/C#` pack.
- [`skills/stack-react/SKILL.md`](skills/stack-react/SKILL.md): optional `React/Next.js/TypeScript` pack.
- [`skills/stack-nestjs/SKILL.md`](skills/stack-nestjs/SKILL.md): optional `NestJS/Node/TypeScript` pack.
- [`templates/AGENTS.md`](templates/AGENTS.md): project-level instruction file for installed repos.
- [`scripts/install.sh`](scripts/install.sh): macOS/Linux installer with stack detection.
- [`scripts/install.ps1`](scripts/install.ps1): PowerShell installer with stack detection.
- [`docs/skills.md`](docs/skills.md): how to combine core roles with stack packs.
- [`docs/efficient-prompting.md`](docs/efficient-prompting.md): concise prompt templates.

## Recommended Design

Use a layered model:

- Core role + core skill for the job being done.
- Add one or more stack packs only when the project needs them.

Examples:

- Review a legacy API: `Code Reviewer` + `$stack-dotnet`
- Build a new dashboard screen: `Builder` + `$stack-react`
- Diagnose a NestJS auth failure: `Debugger` + `$stack-nestjs`
- Understand a mixed frontend/backend repo: `Codebase Understanding` + only the relevant stack packs

This keeps prompts lean and prevents irrelevant framework rules from loading into every task.

## Install Into A Project

From this repository:

```bash
./scripts/install.sh /path/to/your/project
```

PowerShell:

```powershell
.\scripts\install.ps1 -TargetPath C:\path\to\your\project
```

The installer always copies the core agents, checklists, and base skills. It then:

1. Detects common stacks from the target project.
2. Prompts once to confirm or override the stack packs to install.
3. Copies only the selected stack skills.

You can also skip the prompt and force packs:

```bash
./scripts/install.sh /path/to/your/project --stacks dotnet,react
./scripts/install.sh /path/to/your/project --stacks none
```

```powershell
.\scripts\install.ps1 -TargetPath C:\path\to\your\project -Stacks dotnet,react
.\scripts\install.ps1 -TargetPath C:\path\to\your\project -Stacks none
```

The installer creates:

```text
<target-project>/.codex/agents/
<target-project>/.codex/checklists/
<target-project>/.codex/skills/
<target-project>/AGENTS.md
```

If the target project already has `AGENTS.md`, the installer writes `AGENTS.personal-agent-base.md` instead.

## Use In Projects

For small tasks, use one base skill plus one stack pack at most.

- `$base-codebase-understanding`
- `$base-code-reviewer`
- `$base-debugger`
- `$base-builder`

Add only the relevant stack guidance:

- `$stack-dotnet`
- `$stack-react`
- `$stack-nestjs`

Use `$base-agent-team` only when you need planning, implementation, review, and verification across multiple roles.

## Principles

- Understand the existing project before editing.
- Keep diffs focused and production-ready.
- Avoid deprecated syntax, APIs, and tools.
- Avoid over-engineered or generic solutions.
- Prefer SOLID, readable, maintainable code when adding or changing implementation.
- Load only the context relevant to the current task.

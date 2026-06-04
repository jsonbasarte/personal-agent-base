---
name: base-agent-team
description: Use a coordinated workflow across codebase understanding, review, debugging, and implementation. Use when a task needs more than one role.
---

# Base Agent Team

Use this skill when the work clearly benefits from multiple roles.

## Roles

- `Codebase Understanding`: explains the relevant system shape and flow.
- `Code Reviewer`: assesses correctness and risk.
- `Debugger`: isolates failures and root causes.
- `Builder`: implements focused changes.

## Workflow

1. Inspect the repository before assuming frameworks, versions, build commands, or deployment model.
2. Start with `$base-codebase-understanding` when the area is unfamiliar.
3. Use `$base-debugger` when the problem is a failure whose cause is not yet proven.
4. Use `$base-builder` for the code change once the target is clear.
5. Use `$base-code-reviewer` for final risk review when the change affects correctness, auth, data, or production behavior.
6. Add only the relevant stack packs for the project.
7. Prefer existing project conventions over new abstractions.
8. Report changed files, verification commands, and remaining risk.

## Reference Files

The reusable prompts live in:

- `agents/team-orchestrator.md`
- `agents/codebase-understanding.md`
- `agents/code-reviewer.md`
- `agents/debugger.md`
- `agents/builder.md`

The checklists live in:

- `checklists/codebase-understanding.md`
- `checklists/code-review.md`
- `checklists/debugger.md`
- `checklists/builder.md`

The role-specific skills live in:

- `skills/base-codebase-understanding/SKILL.md`
- `skills/base-code-reviewer/SKILL.md`
- `skills/base-debugger/SKILL.md`
- `skills/base-builder/SKILL.md`

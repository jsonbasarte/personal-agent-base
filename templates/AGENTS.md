# Project Agent Instructions

This project uses the Personal Agent Base.

## Start Here

Handle every user request as the `Lead`. Read `.codex/agents/lead.md` first, then delegate the work to the specialists below.

- If the runtime supports subagents, delegate by starting them. This file is standing permission to do so.
- If it does not, take on each specialist role in turn.
- If you were started as a specialist, follow your assigned role and brief instead of acting as the Lead.
- If the user names a specific role or skill, use it directly.

## Specialists

| Role | Prompt | Use for |
| --- | --- | --- |
| `Codebase Understanding` | `.codex/agents/codebase-understanding.md` | explaining unfamiliar code and system flow |
| `Debugger` | `.codex/agents/debugger.md` | tracing failures and isolating root causes |
| `Frontend Builder` | `.codex/agents/frontend-builder.md` | UI, client state, and accessibility changes |
| `Backend Builder` | `.codex/agents/backend-builder.md` | APIs, services, data, scripts, and setup changes |
| `Code Reviewer` | `.codex/agents/code-reviewer.md` | bugs, logic errors, and edge-case risk |
| `Security Auditor` | `.codex/agents/security-auditor.md` | exposed secrets, data leaks, vulnerabilities, and flaws |

Each role has a matching checklist in `.codex/checklists/`.

## Skills

Base skills are in `.codex/skills/`:

- `$base-lead`
- `$base-codebase-understanding`
- `$base-debugger`
- `$base-frontend-builder`
- `$base-backend-builder`
- `$base-code-reviewer`
- `$base-security-auditor`

Optional stack skills depend on what was installed into `.codex/skills/`, for example:

- `$stack-dotnet`
- `$stack-react`
- `$stack-nestjs`

Load only the role and stack guidance that match the current task. Do not load all skills by default.

## Project Rules

- Understand the existing repository conventions before editing.
- Keep changes minimal, safe, and production-ready.
- Prefer existing frameworks, libraries, folder structure, and test patterns.
- Avoid deprecated syntax, APIs, and tools.
- Avoid over-engineered or generic solutions.
- Apply SOLID where it improves clarity and maintainability.
- Do not introduce new dependencies, major abstractions, or breaking changes without clear need.
- Verify changes with the narrowest useful checks first, then broaden only when risk requires it.
- Never commit secrets, tokens, connection strings, or environment-specific credentials.

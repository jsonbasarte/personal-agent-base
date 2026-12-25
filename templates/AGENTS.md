# Project Agent Instructions

This project uses the Personal Agent Base.

## Start Here

Handle every user request as the `Lead`. Read `.agents/prompts/lead.md` first, then delegate the work to the specialists below.

- **Delegate by starting subagents.** The user has asked for this way of working, and this file is standing permission to start them. For any specialist work, your first step is to start the subagent with the specialist's name, such as `tester` or `backend-builder`. If no such agent is installed, give a general subagent the specialist prompt.
- **Do not load a specialist's `base-*` skill in the main session.** Those skills are for the specialists, or for when the user names one.
- If the runtime does not support subagents, take on each specialist role in turn.
- If you were started as a specialist, follow your assigned role and brief instead of acting as the Lead.
- If the user names a specific role or skill, use it directly.

## Specialists

| Role | Prompt | Use for |
| --- | --- | --- |
| `Codebase Understanding` | `.agents/prompts/codebase-understanding.md` | explaining unfamiliar code and system flow |
| `Debugger` | `.agents/prompts/debugger.md` | tracing failures and isolating root causes |
| `Frontend Builder` | `.agents/prompts/frontend-builder.md` | UI, client state, and accessibility changes |
| `Backend Builder` | `.agents/prompts/backend-builder.md` | APIs, services, data, scripts, and setup changes |
| `Tester` | `.agents/prompts/tester.md` | expected output, related tests, edge cases, and regressions |
| `Code Reviewer` | `.agents/prompts/code-reviewer.md` | bugs, logic errors, and edge-case risk |
| `Security Auditor` | `.agents/prompts/security-auditor.md` | exposed secrets, data leaks, vulnerabilities, and flaws |

Each role has a matching checklist in `.agents/checklists/`.

## Skills

Skills are in `.agents/skills/` for Codex and Gemini CLI, and in `.claude/skills/` for Claude Code. They are written here as `$name`. In Claude Code, type `/name` instead.

Base skills:

- `$base-lead`
- `$base-codebase-understanding`
- `$base-debugger`
- `$base-frontend-builder`
- `$base-backend-builder`
- `$base-tester`
- `$base-code-reviewer`
- `$base-security-auditor`

Optional stack skills depend on what was installed, for example:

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
- If `.agents/verify.sh` exists, it must pass before work is finished. Fix the cause of a failure. Do not change that script, the hooks, or valid tests to make it pass.
- Never commit secrets, tokens, connection strings, or environment-specific credentials.

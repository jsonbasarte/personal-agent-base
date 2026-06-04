# Project Agent Instructions

This project uses the Personal Agent Base.

## Roles

- `Codebase Understanding`: explain unfamiliar code and system flow.
- `Code Reviewer`: find bugs, logic errors, and edge-case risk.
- `Debugger`: trace failures and isolate root causes.
- `Builder`: implement features, fixes, refactors, tests, and setup tasks.

## How To Use

- Use `.codex/agents/codebase-understanding.md` when you need to understand the code before changing it.
- Use `.codex/agents/code-reviewer.md` for review, risk analysis, and final findings.
- Use `.codex/agents/debugger.md` for failures, bugs, and diagnosis work.
- Use `.codex/agents/builder.md` for implementation work.
- Use `.codex/agents/team-orchestrator.md` when a task needs multiple roles.

## Skills

Base skills:

- `$base-codebase-understanding`
- `$base-code-reviewer`
- `$base-debugger`
- `$base-builder`
- `$base-agent-team`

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

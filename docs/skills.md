# Skills Guide

This repo separates role skills from stack skills.

- Role skills answer: "What kind of work is this?"
- Stack skills answer: "What technology rules matter here?"

Use them together only when needed.

## Base Skills

- `$base-lead`: receive any request, delegate it, and return one result.
- `$base-codebase-understanding`: explain unfamiliar code and feature flow.
- `$base-debugger`: diagnose failures and isolate root cause.
- `$base-frontend-builder`: implement UI, client state, and accessibility changes.
- `$base-backend-builder`: implement APIs, services, data, scripts, and setup work.
- `$base-tester`: check expected output, run related tests, and cover edge cases and regressions.
- `$base-code-reviewer`: review code for bugs, edge cases, and risk.
- `$base-security-auditor`: find exposed secrets, data leaks, vulnerabilities, and design flaws.

## Stack Skills

- `$stack-dotnet`: `.NET`, `C#`, ASP.NET Core, and common .NET backend patterns.
- `$stack-react`: React, Next.js, and TypeScript UI patterns.
- `$stack-nestjs`: NestJS and TypeScript backend patterns.

## Calling Skills In Each Tool

This guide writes skills as `$name`, which is the Codex form.

- **Codex:** type `$base-tester`.
- **Claude Code:** type `/base-tester`.
- **Gemini CLI:** ask for the skill by name, such as "use the base-tester skill".

## How To Combine Them

Start with `$base-lead` and let it choose, or call a specialist directly when you already know which one you need. Most tasks should use:

- one specialist skill
- zero or one stack skill

Examples:

```text
Use $base-codebase-understanding and $stack-dotnet only.
```

```text
Use $base-frontend-builder and $stack-react only.
```

```text
Use $base-debugger and $stack-nestjs only.
```

```text
Use $base-security-auditor and $stack-dotnet only.
```

Use multiple stack skills only when the project or task genuinely crosses those boundaries.

## When The Lead Uses Several Specialists

`$base-lead` accepts every request but assigns more than one specialist only when the task needs it, such as:

- understand first, then implement
- debug first, then fix
- implement first, then test and perform a final review
- change auth or data handling, then run a security audit
- coordinate across backend and frontend with different risk profiles

## Context Rule

Do not load every skill by default.

Load only the role and stack guidance required for the current task. This keeps prompts focused and reduces noise from irrelevant framework rules.

## Currentness Rule

The base skills stay stack-agnostic. Stack skills should avoid version-specific claims unless the repository proves the version. When a change depends on current framework behavior, verify against the relevant official documentation.

# Skills Guide

This repo separates role skills from stack skills.

- Role skills answer: "What kind of work is this?"
- Stack skills answer: "What technology rules matter here?"

Use them together only when needed.

## Base Skills

- `$base-codebase-understanding`: explain unfamiliar code and feature flow.
- `$base-code-reviewer`: review code for bugs, edge cases, and risk.
- `$base-debugger`: diagnose failures and isolate root cause.
- `$base-builder`: implement scoped changes, refactors, tests, and setup work.
- `$base-agent-team`: coordinate across multiple roles.

## Stack Skills

- `$stack-dotnet`: `.NET`, `C#`, ASP.NET Core, and common .NET backend patterns.
- `$stack-react`: React, Next.js, and TypeScript UI patterns.
- `$stack-nestjs`: NestJS and TypeScript backend patterns.

## How To Combine Them

Most tasks should use:

- one base skill
- zero or one stack skill

Examples:

```text
Use $base-codebase-understanding and $stack-dotnet only.
```

```text
Use $base-builder and $stack-react only.
```

```text
Use $base-debugger and $stack-nestjs only.
```

Use multiple stack skills only when the project or task genuinely crosses those boundaries.

## When To Use The Team Skill

Use `$base-agent-team` only when the task clearly needs multiple roles, such as:

- understand first, then implement
- debug first, then fix
- implement first, then perform a final review
- coordinate across backend and frontend with different risk profiles

## Context Rule

Do not load every skill by default.

Load only the role and stack guidance required for the current task. This keeps prompts focused and reduces noise from irrelevant framework rules.

## Currentness Rule

The base skills stay stack-agnostic. Stack skills should avoid version-specific claims unless the repository proves the version. When a change depends on current framework behavior, verify against the relevant official documentation.

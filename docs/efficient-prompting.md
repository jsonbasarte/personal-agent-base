# Efficient Prompting

Use the smallest combination that matches the task. Skills are written as `$name` for Codex. In Claude Code type `/name`, and in Gemini CLI ask for the skill by name.

Default rule:

- start with `$base-lead` when you want the team to choose the specialist
- name one specialist skill when you already know which one you need
- add one stack skill only if needed

## Best Default Prompt

```text
Use $base-lead.

This is an existing project. Follow current naming, folder structure, coding style, tooling, and test patterns. Keep changes minimal and production-ready.

Task: ...
Verification: run the narrowest relevant checks and summarize results.
```

## Unfamiliar Code

```text
Use $base-codebase-understanding and $stack-dotnet only.

Explain how this feature works today. Read only the relevant folders and trace the request flow end to end.
Scope: ...
```

## Frontend And Backend Implementation

```text
Use $base-frontend-builder and $stack-react only.

Existing project. Follow current component, routing, state, styling, and test patterns. Avoid new abstractions unless required.

Task: ...
Verification: run focused checks only.
```

```text
Use $base-backend-builder and $stack-nestjs only.

Existing project. Follow current module, validation, data access, and test patterns. State any API contract change.

Task: ...
Verification: run focused checks only.
```

## Testing

```text
Use $base-tester only.

Verify this change against the expected output. Run only the tests related to the changed files, then cover edge cases and regressions. Do not change production code.

Expected: ...
Scope: ...
```

## Review

```text
Use $base-code-reviewer and $stack-nestjs only.

Review this change for correctness, edge cases, auth/data risk, and missing tests. Findings first.

Scope: ...
```

## Security Audit

```text
Use $base-security-auditor only.

Audit this scope for exposed keys, sensitive data exposure, vulnerabilities, and design flaws. Findings first, ordered by severity. Do not print secret values or change code.

Scope: ...
```

## Debugging

```text
Use $base-debugger and $stack-dotnet only.

Trace this failure, identify the most likely root cause with evidence, and suggest the smallest safe fix.

Symptom: ...
```

## Larger Work

```text
Use $base-lead with $stack-react and $stack-nestjs.

Understand the area first, settle the API contract, implement both sides, test the change, then review the result. Keep context focused and avoid loading unrelated framework guidance.

Task: ...
```

## Token-Saving Rules

- Load only the files relevant to the task.
- Name the feature, folder, endpoint, or component when you know it.
- Avoid pasting large files into the prompt.
- Ask for focused verification instead of full-suite verification by default.
- Call a specialist skill directly when routing is not needed.
- Do not load multiple stack packs unless the task crosses those boundaries.

# Efficient Prompting

Use the smallest combination that matches the task.

Default rule:

- one base skill
- add one stack skill only if needed

## Best Default Prompt

```text
Use $base-builder only.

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

## Implementation

```text
Use $base-builder and $stack-react only.

Existing project. Follow current component, routing, state, styling, and test patterns. Avoid new abstractions unless required.

Task: ...
Verification: run focused checks only.
```

## Review

```text
Use $base-code-reviewer and $stack-nestjs only.

Review this change for correctness, edge cases, auth/data risk, and missing tests. Findings first.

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
Use $base-agent-team with $stack-react.

Understand the area first, then implement the change, then review the result. Keep context focused and avoid loading unrelated framework guidance.

Task: ...
```

## Token-Saving Rules

- Load only the files relevant to the task.
- Name the feature, folder, endpoint, or component when you know it.
- Avoid pasting large files into the prompt.
- Ask for focused verification instead of full-suite verification by default.
- Use the team skill only when multiple roles are truly needed.
- Do not load multiple stack packs unless the task crosses those boundaries.

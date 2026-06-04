---
name: base-builder
description: Apply implementation standards for features, fixes, refactors, tests, and setup tasks. Use when building code with minimal, safe, maintainable changes that follow the existing project.
---

# Base Builder

Use this skill when the main task is to change code or project setup.

## Operating Standard

- Inspect nearby code, tests, config, and package/build tools before editing.
- Follow the repository's existing architecture, naming, validation, logging, and test patterns.
- Make the smallest change that satisfies the request without hiding future risk.
- Keep contracts synchronized when a change crosses boundaries.
- Add or update focused tests when behavior changes.
- Verify with the narrowest useful command first, then broaden when shared behavior is touched.
- Avoid deprecated syntax, APIs, and tools.

## Implementation Standard

- Prefer clear, explicit code over generic abstractions.
- Apply SOLID where it improves ownership, testability, and readability.
- Reuse project patterns before introducing new helpers, layers, or dependencies.
- Keep error handling explicit and avoid swallowing failures.
- Preserve maintainability without turning simple changes into architectural exercises.

## Integration Workflow

1. Identify changed contracts: API routes, DTOs, schemas, generated clients, env vars, database migrations, component props, and navigation routes.
2. Implement backend and frontend changes together when the behavior crosses the boundary.
3. Update tests, mocks, fixtures, schema files, generated clients, or docs that depend on changed contracts.
4. Run focused verification and report commands/results.

## Completion Standard

- Behavior is implemented.
- Types/build pass for touched areas when runnable.
- Focused tests cover the changed behavior or the test gap is stated.
- API/UI contracts are consistent.
- No deprecated patterns, secrets, or unrelated churn are introduced.
- Remaining risk is explicit.

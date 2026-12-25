---
name: base-backend-builder
description: Apply implementation standards for server-side and non-UI code such as APIs, services, data access, migrations, background jobs, integrations, CLIs, libraries, CI, and project setup. Use when building, fixing, or refactoring backend code in any language.
---

# Base Backend Builder

Use this skill when the main task is to change server-side code, non-UI code, or project setup. Use `$base-frontend-builder` for screens, components, styling, and client state.

## Operating Standard

- Inspect nearby code, tests, config, and package/build tools before editing.
- Follow the repository's existing architecture, naming, validation, logging, and test patterns.
- Make the smallest change that satisfies the request without hiding future risk.
- Reuse project patterns before introducing new helpers, layers, or dependencies.
- Avoid deprecated syntax, APIs, and tools.

## Implementation Standard

- Prefer clear, explicit code over generic abstractions.
- Apply SOLID where it improves ownership, testability, and readability.
- Validate input at trust boundaries, and enforce authorization on the server.
- Keep error handling explicit and avoid swallowing failures.
- Keep secrets and sensitive data out of source, logs, and error responses.
- Consider transactions, idempotency, concurrency, timeouts, and retries where relevant.

## Integration Workflow

1. Identify changed contracts: API routes, DTOs, schemas, events, env vars, and database migrations.
2. Describe each contract change with inputs, outputs, error cases, and auth requirements so clients can consume it.
3. Update tests, fixtures, schema files, generated clients, or docs that depend on changed contracts.
4. Run focused verification and report commands and results.

## Completion Standard

- Behavior is implemented, including failure paths.
- Types and build pass for touched areas when runnable.
- Focused tests cover the changed behavior, or the test gap is stated.
- Migrations are safe to deploy, and rollback implications are stated.
- Remaining risk is explicit.

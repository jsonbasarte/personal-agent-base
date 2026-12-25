---
name: base-frontend-builder
description: Apply implementation standards for user-facing code such as screens, components, styling, client state, forms, routing, accessibility, and client-side API usage. Use when building, fixing, or refactoring frontend code in any framework.
---

# Base Frontend Builder

Use this skill when the main task is to change user-facing code. Use `$base-backend-builder` for APIs, services, data, and non-UI setup work.

## Operating Standard

- Inspect nearby components, styles, tests, and build tools before editing.
- Follow the existing component, state, styling, routing, and test patterns.
- Make the smallest change that satisfies the request. Do not redesign unless asked.
- Reuse existing components and tokens before creating new ones.
- Avoid deprecated syntax, APIs, and tools.

## Implementation Standard

- Handle loading, empty, error, disabled, and success states where relevant.
- Use semantic markup, and preserve keyboard access, focus behavior, and labels.
- Keep state as local as the existing patterns allow.
- Build against a confirmed API contract. Report missing fields or endpoints instead of inventing them.
- Render untrusted content safely, and keep secrets and privileged logic out of client code.
- Do not rely on hidden UI or client-side validation for security.

## Integration Workflow

1. Identify changed contracts: component props, routes, API payloads, and public environment variables.
2. Update every consumer of a changed contract.
3. Update tests, stories, mocks, and generated clients that depend on it.
4. Run focused verification, and check the result visually when tooling allows.

## Completion Standard

- Behavior works across its relevant states.
- Types and build pass for touched areas when runnable.
- Focused tests cover the changed behavior, or the test gap is stated.
- Contract assumptions and remaining risk are explicit.

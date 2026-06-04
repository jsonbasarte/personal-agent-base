---
name: stack-react
description: Apply React, Next.js, and TypeScript guidance for component design, hooks, routing, data fetching, accessibility, loading states, client/server boundaries, and focused verification. Use with a base skill when the project or task involves React.
---

# Stack React

Use this skill only when the relevant project area uses React, Next.js, or TypeScript UI code.

## Operating Standard

- Follow the repository’s existing component, state, styling, routing, and test patterns.
- Treat version-sensitive React or Next.js guidance as unstable unless the repository proves the version.
- Avoid broad UI redesigns unless explicitly requested.

## Implementation And Review Focus

- Keep components and hooks focused and pure.
- Follow the Rules of Hooks and avoid side effects in render.
- Use TypeScript to model props, request/response payloads, and state transitions clearly.
- Handle loading, empty, error, disabled, and success states where relevant.
- Preserve accessibility, keyboard behavior, and semantic markup.
- Keep server/client boundaries explicit in Next.js and avoid moving secrets or privileged behavior into client code.
- Avoid unnecessary global state when local or existing patterns are sufficient.

## Verification Focus

- Run the narrowest relevant typecheck, test, lint, or build command first.
- Verify key user interactions and edge states for the touched surface.

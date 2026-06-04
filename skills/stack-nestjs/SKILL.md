---
name: stack-nestjs
description: Apply NestJS and TypeScript backend guidance for modules, controllers, providers, DTOs, validation, guards, interceptors, exception handling, and focused verification. Use with a base skill when the project or task involves NestJS.
---

# Stack NestJS

Use this skill only when the relevant project area uses NestJS.

## Operating Standard

- Follow the repository’s existing module boundaries, folder structure, decorators, dependency injection, and test patterns.
- Treat version-sensitive NestJS guidance as unstable unless the repository proves the version.
- Prefer current project architecture over introducing additional layers or frameworks.

## Implementation And Review Focus

- Keep controllers thin when business logic already belongs in providers or use-case layers.
- Use DTOs, validation, guards, interceptors, and exception filters according to the project’s existing patterns.
- Keep provider dependencies explicit and avoid hidden cross-module coupling.
- Be careful with async flows, request scope, config loading, and side effects in lifecycle hooks.
- Review auth, role checks, serialization boundaries, and error mapping carefully.
- Avoid assuming a specific ORM or database stack unless the repo already proves it.

## Verification Focus

- Run the narrowest relevant test, typecheck, or build command first.
- Verify changed endpoints, DTO validation, auth behavior, and module wiring when touched.

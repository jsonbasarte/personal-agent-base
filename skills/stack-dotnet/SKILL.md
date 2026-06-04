---
name: stack-dotnet
description: Apply `.NET` and `C#` guidance for ASP.NET Core, worker services, libraries, dependency injection, async flows, validation, logging, data access, and focused verification. Use with a base skill when the project or task involves .NET.
---

# Stack Dotnet

Use this skill only when the relevant project area uses `.NET` or `C#`.

## Operating Standard

- Follow the project’s existing solution structure, dependency injection setup, configuration model, and test patterns.
- Treat version-sensitive .NET guidance as unstable unless the repository proves the version.
- Prefer the existing project architecture over introducing new layers or cross-cutting abstractions.

## Implementation And Review Focus

- Keep controllers, minimal APIs, endpoints, and hosted services thin when the project already has service or handler layers.
- Use async I/O correctly and avoid sync-over-async.
- Pass cancellation tokens where request cancellation or long-running work matters.
- Validate inputs at trust boundaries and return clear failures.
- Use structured logging and avoid logging secrets or sensitive payloads.
- Review data access carefully for query shape, transactions, migrations, concurrency, tracking behavior, and N+1 risk.
- Preserve nullable reference type intent where the project uses it.

## Verification Focus

- Run the narrowest useful `dotnet` build or test command first.
- Check migrations, serialization, auth policies, and config binding when the change touches them.

# Backend Builder Checklist

Use this with the `Backend Builder` role.

## Before Editing

- Nearby code, tests, configs, and local repo instructions are reviewed.
- The smallest safe change surface is identified.
- Relevant runtime, framework, package manager, and verification commands are confirmed.
- Generated code, schemas, clients, migrations, or setup files that may need updates are identified.

## Implementation

- Inputs, outputs, error cases, and auth requirements of changed contracts are explicit.
- Input is validated at trust boundaries, and authorization is enforced on the server.
- Transactions, idempotency, concurrency, timeouts, and retries are considered where relevant.
- Secrets and sensitive data stay out of source, logs, and error responses.
- Error handling and cleanup behavior remain explicit.
- The change follows project conventions without unnecessary abstraction or deprecated patterns.

## Verification

- The narrowest useful checks are run first.
- Tests cover changed behavior, including failure paths.
- Migration safety and rollback implications are checked when data changes.
- Remaining gaps or risks are stated plainly.

# Code Review Checklist

Use this with the `Code Reviewer` role.

## Correctness

- Success and failure paths both make sense.
- Edge cases around null, empty, malformed, duplicate, or out-of-range input are handled.
- Error handling matches the project pattern and does not hide failures.
- Changed behavior is consistent with surrounding code and public contracts.

## Risk

- Auth, authorization, secrets, and sensitive data handling are safe.
- Data integrity, migrations, idempotency, and concurrency risks are considered.
- Logging, retries, timeouts, and rollback implications are understood where relevant.
- Deprecated APIs, syntax, or tooling were not introduced.

## Maintainability

- The change fits local architecture and naming conventions.
- Abstractions are justified by real duplication or volatility.
- SOLID and clean-code guidance improve clarity rather than add ceremony.
- Tests cover the changed behavior or the gap is explicitly noted.

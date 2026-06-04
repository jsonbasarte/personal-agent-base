# Builder Checklist

Use this with the `Builder` role.

## Before Editing

- Nearby code, tests, configs, and local repo instructions are reviewed.
- The smallest safe change surface is identified.
- Relevant runtime, framework, package manager, and verification commands are confirmed.
- Generated code, schemas, clients, migrations, or setup files that may need updates are identified.

## Implementation

- The change follows current project conventions.
- Deprecated syntax, APIs, or tools are not introduced.
- The solution avoids unnecessary abstraction or cross-project assumptions.
- SOLID is applied where it improves clarity and ownership.
- Error handling, validation, and cleanup behavior remain explicit.

## Verification

- The narrowest useful checks are run first.
- Tests are added or updated when behavior changed.
- Any manual verification is documented clearly.
- Remaining gaps or risks are stated plainly.

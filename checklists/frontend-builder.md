# Frontend Builder Checklist

Use this with the `Frontend Builder` role.

## Before Editing

- Nearby components, styles, tests, and local repo instructions are reviewed.
- Existing components, tokens, and state patterns that can be reused are identified.
- The API contract the UI depends on is confirmed, not assumed.
- Relevant framework, package manager, and verification commands are confirmed.

## Implementation

- Loading, empty, error, disabled, and success states are handled where relevant.
- Markup is semantic, and keyboard access, focus, and labels work.
- Layout holds at the screen sizes the project supports.
- Untrusted content is rendered safely.
- No secrets or privileged logic are shipped to the client.
- No unrelated redesign, dependency, or deprecated pattern is introduced.

## Verification

- The narrowest useful checks are run first.
- Tests, stories, mocks, or generated clients are updated when behavior changed.
- Key interactions and edge states are checked, visually when tooling allows.
- Remaining gaps or risks are stated plainly.

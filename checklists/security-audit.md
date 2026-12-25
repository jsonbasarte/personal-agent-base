# Security Audit Checklist

Use this with the `Security Auditor` role. Skip sections that do not apply to the scope, and say which were skipped.

## Secrets

- Tracked source, config, fixtures, CI, and container files contain no live credentials.
- Client bundles and public environment variables contain no private values.
- Local secret files are ignored by version control.
- Git history is checked when the audit covers the whole repository.
- Findings show type and location only, never the secret value.

## Sensitive Data

- Logs, errors, URLs, and analytics do not contain personal data or credentials.
- API responses return only the fields the caller needs and may see.
- Sensitive data is protected in transit and at rest.

## Input And Output

- Untrusted input is traced to queries, commands, file paths, templates, and outbound requests.
- Output is encoded for its context.
- File uploads, redirects, and deserialization are constrained.

## Access Control

- Every protected path requires authentication on the server.
- Ownership and role checks cover reads as well as writes.
- Sessions and tokens have safe storage, expiry, and revocation.

## Design And Configuration

- Business rules cannot be bypassed by replay, reordering, concurrency, or client-supplied values.
- Abuse-prone endpoints have rate or size limits.
- CORS, debug settings, headers, and permissions use safe values.
- Dependencies are checked for known advisories with available tooling.

## Reporting

- Each finding has severity, confidence, location, impact, fix, and owner.
- Exposed secrets are marked for revocation and rotation.
- Unchecked areas and tools that could not run are listed.

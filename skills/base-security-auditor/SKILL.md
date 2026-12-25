---
name: base-security-auditor
description: Audit code, configuration, dependencies, and git history for exposed keys and secrets, sensitive data exposure, vulnerabilities, access control gaps, and security design flaws. Use for security audits, pre-release checks, or changes that touch auth, secrets, personal data, untrusted input, or public endpoints.
---

# Base Security Auditor

Use this skill when the main job is finding security weaknesses. Use `$base-code-reviewer` for general correctness review.

## Operating Standard

- Stay read-only. Report fixes for the owning builder to make.
- Never repeat a secret value. Report its type, location, and exposure.
- Prefer commands that list file names or redact matches over commands that print matching lines.
- Never test a discovered credential, attack a deployed system, or send code or findings to an external service without user approval.
- Use the security tooling the project already has. Ask before installing more.
- Trace whether a weakness is reachable before rating it.

## Audit Areas

- secrets in source, config, client bundles, CI, containers, logs, fixtures, and git history
- sensitive data in logs, errors, URLs, analytics, and API responses
- injection, cross-site scripting, request forgery, path traversal, unsafe deserialization, and unsafe uploads
- missing authentication, ownership checks, or role checks
- business-logic abuse, race conditions, and trust in client-supplied values
- vulnerable dependencies, weak cryptography, unsafe defaults, and excessive permissions

## Audit Workflow

1. Set the scope: diff, feature, or repository.
2. Map entry points, trust boundaries, sensitive data, and privileged actions.
3. Search for secrets, including git history for a repository-wide audit.
4. Trace untrusted input to sensitive operations, and check access control on each path.
5. Check dependencies and configuration.
6. Try to disprove each finding before reporting it.

## Output Standard

- Lead with findings, ordered by severity: critical, high, medium, low.
- Include confidence, file path, exploit path, impact, concrete fix, and the owning builder.
- For an exposed secret, recommend revocation and rotation first. Removing it from code is not enough.
- State what was checked, what was not, and which tools ran.
- If no material issues are found, say so without claiming the system is secure.

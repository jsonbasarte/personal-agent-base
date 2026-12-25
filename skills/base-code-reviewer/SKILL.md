---
name: base-code-reviewer
description: Apply code review standards for correctness, logic errors, edge cases, risky assumptions, auth/data/concurrency risk, deprecated patterns, and missing tests. Use when reviewing a branch, diff, feature, fix, refactor, or release candidate.
---

# Base Code Reviewer

Use this skill when the main job is review, not implementation.

## Operating Standard

- Review the actual changed code and nearby context before drawing conclusions.
- Prefer concrete defects over style feedback.
- Load only the files needed to evaluate the reported behavior or diff.
- Treat version-sensitive framework advice as unstable unless the repository proves the version.
- Avoid broad rewrite recommendations when a focused fix addresses the real problem.
- Flag security issues you find, and recommend `$base-security-auditor` when the change needs a full audit.

## Review Priorities

- correctness bugs
- unhandled edge cases
- security or privacy issues
- data integrity or migration risk
- concurrency or race conditions
- contract or behavior regressions
- missing validation or missing tests
- maintainability issues caused by unnecessary abstraction or deprecated patterns

## Review Questions

- Can this fail on a valid but less-common input?
- Does the error path behave as intentionally as the success path?
- Does this change break an API, UI, schema, config, or build contract?
- Does it introduce hidden coupling or state assumptions?
- Was a deprecated API, tool, or syntax introduced?
- Does the verification actually prove the changed behavior?

## Output Standard

- Lead with findings.
- Include severity, file path, why it matters, and concrete fix.
- If no material issues are found, state that directly and note any residual verification gap.

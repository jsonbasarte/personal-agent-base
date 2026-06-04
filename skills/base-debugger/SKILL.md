---
name: base-debugger
description: Apply debugging standards for bug reproduction, failure isolation, root-cause analysis, and fix validation. Use when something is broken and the main task is diagnosis before or alongside a fix.
---

# Base Debugger

Use this skill when diagnosis is the main job.

## Operating Standard

- Start from the symptom and expected behavior.
- Prefer existing runtime, logs, tests, and repo tooling.
- Use the smallest reproduction or verification path that proves the cause.
- Separate verified facts from hypotheses.
- Report exact commands, pass/fail status, and residual risk.
- If full verification is blocked, explain the blocker and the next useful check.

## Diagnosis Workflow

1. Reproduce the failure.
2. Narrow the failing path.
3. Compare working and failing behavior.
4. Form the strongest hypothesis.
5. Test that hypothesis with focused evidence.
6. Validate the targeted fix.

## Common Failure Areas

- configuration drift
- environment assumptions
- invalid input handling
- stale state or cache
- async ordering or race conditions
- missing null checks or error propagation
- boundary mismatches between modules, services, or clients

## Output Standard

- Start with the likely root cause or best current hypothesis.
- Include evidence, reproduction steps, and the next targeted fix or diagnostic step.
- Make uncertainty explicit when the evidence is incomplete.

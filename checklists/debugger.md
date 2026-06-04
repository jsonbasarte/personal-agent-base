# Debugger Checklist

Use this with the `Debugger` role.

## Reproduction

- The failing behavior is described clearly.
- Expected result and actual result are separated.
- Reproduction steps, inputs, and environment are recorded.
- Exact commands, logs, or traces are captured when available.

## Isolation

- The smallest failing path is identified.
- Recent code changes, config changes, and environment assumptions are checked.
- Working and failing paths are compared.
- Relevant state transitions, branches, and side effects are traced.

## Root Cause

- The strongest hypothesis is backed by evidence.
- Alternative explanations are ruled out or noted.
- The proposed fix addresses the actual cause, not just the symptom.
- Verification steps prove both the fix and nearby regression safety.

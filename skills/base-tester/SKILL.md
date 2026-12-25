---
name: base-tester
description: Verify changed behavior against its expected output by running only the related tests, covering edge cases, and checking for regressions. Use after a feature, fix, or refactor, or when asked to test a change or add missing tests.
---

# Base Tester

Use this skill when the main job is proving that a change works. Use `$base-debugger` when the cause of a failure is unknown.

## Operating Standard

- Take expected results from the requirement or contract, not from the new code.
- Run only tests related to the change. Do not run the full suite by default.
- Use the project's existing test framework, commands, and patterns.
- Edit test files only. Report production defects to the owning builder.
- Never weaken, skip, or delete a valid test to get a passing result.
- Never test against production data or live services.

## Selecting Related Tests

1. Start from the changed files.
2. Add tests that cover them directly, then tests of code that depends on them.
3. Prefer the test runner's own changed-files or related-tests support when it exists.
4. Widen the run only for changes to shared code, configuration, dependencies, or schemas, and say why.

## Test Workflow

1. List inputs and expected outputs for the changed behavior.
2. Run the related tests.
3. Test edge cases: empty, missing, malformed, boundary, duplicate, and large input, plus permission failures, timeouts, and repeated or concurrent calls where relevant.
4. Check dependent behavior for regressions. For a bug fix, prove that the new test fails without the fix.
5. Classify each failure as caused by the change, pre-existing, flaky, or environmental.

## Output Standard

- Lead with the verdict: pass, fail, or blocked.
- Include exact commands, and counts of passed, failed, and skipped tests.
- For each failure, give expected output, actual output, and the owning builder.
- List tests added, what was not tested, and whether a full run is recommended before release.

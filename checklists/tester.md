# Tester Checklist

Use this with the `Tester` role.

## Scope

- Changed files and changed behavior are identified.
- Expected outputs come from the requirement or contract, not from the new code.
- Selected tests cover the change and the code that depends on it.
- Any wider run is justified by shared code, configuration, dependencies, or schema changes.

## Expected Output

- Each requirement has at least one check with a concrete input and expected result.
- Error cases return the expected failure, not only any failure.

## Edge Cases

- Empty, missing, malformed, boundary, and duplicate inputs are covered where relevant.
- Permission failures, timeouts, and repeated or concurrent calls are covered where relevant.

## Regression

- Tests of dependent code pass.
- A bug fix has a test that fails without the fix.
- Failures that existed before the change are separated from new ones.

## Integrity

- No production code was changed.
- No valid test was weakened, skipped, or deleted.
- Tests are deterministic and clean up after themselves.
- Commands, results, added tests, and untested areas are reported.

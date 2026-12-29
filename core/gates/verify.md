# Verify Gate
- **Trigger**: Mandatory before claiming any code/config task is done. *(Skip for read-only; docs-only checks formatting/links only.)*
- **Blocked until**: Every code/config change has passing automated checks OR a Manual Test Plan.

## Rules
- Run affected automated checks (build/compile, tests, linters, typechecks) first; expand to broader suites when shared APIs change.
- Assert observable user/caller behavior across normal, empty, boundary, and error cases—never internal implementation wiring.
- Prefer lightweight fakes over heavy mocks, and keep tests deterministic (never use arbitrary sleeps or delays).
- Confirm the bug reproduction from `gates/debug.md` now passes; for performance fixes, report before/after measurements.
- If a check fails due to your edits, loop `debug → implement → review → verify` (`3 → 6 → 7 → 8`) until green.
- If a check fails due to environment, toolchain, permissions, or flaky external infra (not your edits), STOP editing code, report the exact blocker, and provide a Manual Test Plan if checks cannot run.
- **Circuit breaker**:
  - Reset the same-error count whenever the error changes.
  - After **2 failed attempts** on the same error, write down the shared premise, test it directly, and pivot to a new hypothesis.
  - STOP and escalate if the same error persists after **3 total attempts**.
  - STOP and escalate if edits oscillate or yield no new diagnostic signal.
  - STOP and escalate if **7 total loops** occur.
- Do not fix unrelated pre-existing test failures; report them separately and prove your change's checks pass.
- When automation is unavailable, output a **Manual Test Plan** with: (1) Preconditions, (2) Numbered steps, (3) Expected pass/fail outcomes.
- Never extrapolate a full pass from a partial check.
- Never fabricate check output.

## Exit
- Report exact checks/commands + passing results, any Manual Test Plan, and all unverified paths.

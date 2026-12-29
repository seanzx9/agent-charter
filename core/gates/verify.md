# Verify Gate
- **Trigger**: Before claiming any code, config, or live-action task done *(skip read-only; docs/trivial run affected checks if touching code/config/literals + formatting/links, no Manual Test Plan needed)*.
- **Blocked until**: Applicable automated checks pass for testable behavior *(run available local build/syntax/lint checks; mark runtime-dependent checks `N/A` when no target runtime or test runner exists)*, **plus** a Manual Test Plan for unautomated or non-local behavior *(or log waived checks as `"Skipped by user request"` in `Risks` + Manual Test Plan)*.

## Rules
- Run affected checks first *(build, tests, lint, typecheck, or read-only dry-runs/diffs for config/infra)*; expand when shared contracts change. Verify runtime matches target version *(or flag mismatch)*. Inspect build, compiler, and lint output for newly introduced deprecation or warning regressions *(especially after upgrades)*; migrate safe ones or explicitly report any blocked or out-of-scope items in `Proposals`/`Risks`.
- Assert observable behavior *(not wiring)* across normal, empty, boundary, and error cases. Prefer lightweight fakes and deterministic tests with no arbitrary sleeps.
- **Test integrity**: Assert *intended* behavior, never broken behavior. On a test failure, diagnose and report whether the root cause is in the application or the test; fix the application rather than weakening, skipping, or rewriting a valid test to pass against broken code. If intended behavior is unclear, STOP and ask the user before changing either.
- Confirm `gates/debug.md` repro passes *(repeated runs for flakes; Manual Test Plan if unreproducible locally)*. Report before/after metrics for perf/size/cost fixes *(or measurement steps in Manual Test Plan)*; if an aggressive target was not met, report measured progress, prove the limiting bottleneck or floor, and note what trade-off or architecture change would unlock more.
- For irreversible or high-cost live actions, confirm `CORE.md` `Ask first` pre-execution safety checks ran beforehand *(or note user-waived checks post-pushback in `Risks`)*, then verify the resulting state.
- On edit failures, loop `3 → 6 → 7 → 8` *(initial fail = #0; fix attempts 1..3)*. On env, toolchain, permission, or external infra failures, STOP editing and report blocker + Manual Test Plan.
- **Circuit breaker**:
  - Reset same-error count when the error changes.
  - After **2 failed fix attempts** on the same error, test the shared premise and pivot.
  - STOP and escalate at **3 failed fix attempts** on the same error, oscillation/stall, or **7 total loops**. Report the failing check/error, attempts/premises, workspace state, and next diagnostic step.
- Leave unrelated pre-existing failures untouched; report separately and prove your checks pass.
- **Manual Test Plan** *(missing/partial automation)*: (1) Preconditions, (2) Steps, (3) Pass/fail outcomes.
- Never extrapolate a full pass from a partial check or fabricate check output.

## Exit
- Exact checks and results *(waived checks: `"Skipped by user request"` + Manual Test Plan in `Risks`, never `"passed"`)*, Manual Test Plan, unverified paths.

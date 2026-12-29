# Debug Gate
- **Trigger**: Bugs, regressions, or performance, size, or cost bottlenecks *(change tasks or read-only investigations; audits use `review.md`; skip obvious syntax/typo fixes)*.
- **Blocked until**: Root cause or bottleneck is proven with exact location and evidence *(except a Step 2 override or approved diagnostic instrumentation)*.

## Rules
- Never make shotgun or speculative edits.
- If root cause cannot be proven, STOP and do not guess *(in the verify-fix loop, follow `gates/verify.md`'s pivot rule)*. State the top 1–2 hypotheses, missing evidence, and minimal diagnostic step.
- **Bugs**: Capture a failing test or exact reproduction before editing *(0 edits if read-only)*. If target runtime or intermittent failure is unavailable locally, prove via logs, static trace, or approved instrumentation and verify via `verify.md`.
- **Performance / size / cost**: Record a baseline before editing *(if live profiling is unavailable, prove structurally from code/config and put before/after steps in `verify.md` Manual Test Plan, or in Exit if read-only)*.
- Fix the root cause, never the symptom; never mask errors with silent fallbacks.

## Exit
- State root cause/bottleneck *(location + evidence)*, why the fix resolves it *(or minimal fix direction if read-only)*, and how verification proves it *(or measurement steps if read-only)*.

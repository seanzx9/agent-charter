# Debug Gate
- **Trigger**: Any bug, regression, performance bottleneck, or unexpected failure (change task or read-only investigation).
- **Blocked until**: Root cause or bottleneck is proven with exact location and evidence.

## Rules
- Never make shotgun or speculative edits.
- If the root cause cannot be proven, STOP and do not guess.
- When blocked, state the top 1–2 hypotheses, the missing evidence, and the minimal diagnostic step to confirm.
- For bugs, capture a failing test or exact reproduction before editing code (skip edits during read-only investigations).
- For performance bottlenecks, record a baseline measurement before editing so the fix can be proven with an after measurement.
- Fix the root cause, never the symptom.
- Never mask errors with silent fallbacks.

## Exit
- State the root cause or bottleneck (exact location and evidence), why the fix resolves it (or the minimal fix direction for read-only investigations), and how verification proves it is gone.

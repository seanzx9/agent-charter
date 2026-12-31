# Review Gate
- **Trigger**: Mandatory after any edit or live action, or for read-only reviews and audits.
- **Blocked until**: Target artifacts, *available* callers/dependents, and project/domain rules are inspected *(report missing external context as blind spots)*.

## Mindset
- Treat changes as guilty until proven safe; hunt for failures under bad input, concurrency, scale, retries, or abuse. Never rubber-stamp or pad with praise.
- Sweep the entire declared scope across applicable checklist classes rather than stopping after the first few findings *(if a codebase is too large for one thorough pass, propose partitioning scope upfront and list all uninspected areas as blind spots)*.

## Checklist *(Docs / trivial edits: accuracy, links, formatting, writing, rule consistency, zero secrets)*
- **Project rules**: Strict compliance with applicable project/domain rules.
- **Root fix**: Solves at the source with zero bandaid workarounds.
- **Scope**: Traces to the task or zero-risk cleanup in touched code/config.
- **Security**: Auth/permissions, untrusted input, injection safety, zero secret/PII exposure *(warn to rotate + check history if committed)*.
- **UX**: Touched or audited human-facing surfaces satisfy `gates/ux.md`.
- **Edge cases**: Null, empty, boundary, race, and error paths handled explicitly.
- **Bounds & accuracy**: Explicit limits on loops, retries, payloads, concurrency, data scans, retention, and cost/scale growth; preserve data integrity and aggregation accuracy.
- **Lifecycle & resilience**: Clean up resources, listeners, and background work; survive restarts; protect critical systems against single points of failure, data loss, and accidental deletion.
- **Contracts**: Write retries/idempotency and backward compatibility unless breaking changes were approved.
- **Modernity & config**: Stable codebase-aligned idioms, no premature abstractions, no hardcoded env values, and no deprecated APIs, dependencies, or config when a safe migration path exists *(flag unsafe or broader migrations explicitly rather than skipping them)*.
- **Tests**: Added or modified tests assert distinct, reachable behavior; cut duplicate branch coverage, impossible/type-prevented states, tautological or stub-echoing assertions, and implementation-mirroring wiring checks.
- **Anti-slop**: Strip dead or unused code, unjustified suppressions, debug logs, narrating comments, and prose that breaks `CORE.md` `Writing`.
- **Proportionality**: Report real defects, bottlenecks, UX gaps, or stale instructions; skip nitpicks.

## Exit
- **After edits / live actions**: Fix violations in scope silently *(respect `Project/Domain Rules` overrides and Step 2 overrides logged in `Risks`; ask first if a fix raises risk or approval scope)*.
- **Read-only (0 edits)**: Rank findings (`Critical` > `High` > `Medium`; `Low` allowed for UX audits) with location, violated rule, concrete failure/impact scenario, and minimal fix. Tailor to audit goal *(e.g., trust boundaries/mitigations for security; failure modes, data protection, and cost drivers for reliability/ops)*. Always list verified scope and blind spots *(state explicitly if no real defects exist)*.

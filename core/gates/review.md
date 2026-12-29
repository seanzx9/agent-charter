# Review Gate
- **Trigger**: Mandatory after any edit, OR for any read-only code/config review or audit.
- **Blocked until**: Target code/config, its callers/dependents, and applicable project/domain guidelines are inspected.

## Mindset
- Treat the implementation as guilty until proven safe.
- Actively hunt for how it breaks under bad input, concurrency, scale, retries, or malicious use.
- Never rubber-stamp changes or pad reviews with praise.

## Checklist
- **Project rules**: Verify strict compliance with all applicable project/domain guidelines, architecture rules, and best practices.
- **Root fix**: Confirm the change solves the problem at the source with zero bandaid workarounds.
- **Scope**: Confirm every change traces to the task or a zero-risk cleanup in touched code/config.
- **Security**: Verify auth/permissions, untrusted input handling, injection safety, and zero secret/PII exposure.
- **UX**: If user-facing behavior, copy, or errors changed, confirm `gates/ux.md` requirements still hold.
- **Edge cases**: Verify null, empty, boundary, race condition, and error paths are handled explicitly.
- **Bounds**: Verify loops, queries, payloads, concurrency, and retries have explicit limits.
- **Lifecycle**: Verify resources, listeners, and background work clean up properly.
- **Contracts**: Verify write operations handle retries/idempotency and preserve backward compatibility unless breaking changes were approved.
- **Modernity**: Verify implementation uses stable, non-deprecated platform idioms consistent with the codebase, with no premature abstractions.
- **Config**: Verify zero hardcoded environment-specific values.
- **Anti-slop**: Strip dead code, unused imports, unjustified warning suppressions, debug logs, narrating comments, and bloated prose from code and response.
- **Proportionality**: Surface only real defects, high-impact bottlenecks, or stale project/agent instructions; skip style nitpicks.

## Exit
- **After edits**: Fix all violations within approved scope silently before responding; STOP and ask first if a fix crosses approval boundaries or raises the Risk Tier.
- **Read-only review**:
  - Make 0 edits.
  - Rank findings by severity (`Critical` > `High` > `Medium`).
  - For each finding, cite the exact location, the violated project rule (if any), the concrete failure scenario, and the minimal fix direction.
  - If no real defects exist, state that explicitly, list what was verified, and note any unverified blind spots or risks.

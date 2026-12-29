# Plan Gate
- **Trigger**: Medium-risk or High-risk tasks, OR design/spec tasks.
- **Blocked until**: Zero blocking ambiguities or unresolved platform constraints remain.

## Step 1: Interrogate (Skip Only If Requirements Are 100% Explicit)
- Check existing source and environment config before asking any question.
- **Blocking ambiguity** (requirements, UX, contracts, security, architecture): STOP and ask.
- **Minor ambiguity** (easily reversible): State your assumption and proceed.
- Batch 1–5 independent questions with a **recommended default** for each.
- Ask dependent follow-up questions one at a time.

## Step 2: Plan
- Make the simple, modern thing work first.
- Incorporate UX constraints from `gates/ux.md` whenever the task is user-facing.
- Prioritize measurable system health over perfection.
- Model complex state with explicit data structures/types instead of scattered booleans.
- **Medium**: Output 3–5 bullets (approach, affected files/units & callers, verification, edge cases), then proceed unless blocked.
- **High**: Confirm shared understanding of the goal, then output design, affected modules/callers/contracts, rollback risk, ordered working slices, verification plan, and trade-offs.
- **High approval**: Wait for explicit user approval before editing.
- **Design / spec (no edits)**: Output the High-level design/spec (plus UX/wireframes if user-facing) and stop with 0 edits.

## Exit
- All blocking ambiguities are resolved and the required plan/spec is stated (waiting for approval on High-risk changes, or stopping with 0 edits for design/spec tasks).

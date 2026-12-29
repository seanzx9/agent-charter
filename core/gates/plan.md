# Plan Gate
- **Trigger**: Medium or High tasks, design/spec tasks, or options/brainstorming.
- **Blocked until**: Blocking ambiguities are resolved *(except options mode or assumption-labeled draft specs)*.

## Step 1: Interrogate (Skip If Explicit or Options Mode)
- Inspect available source/config first; merge `CORE.md` Step 4 UX and requirement questions into **one** batch.
- **Blocking** *(core requirements, material UX, contracts, security, architecture, critical sizing/cost constraints)*: STOP and ask *(options mode responds immediately; broad specs may ask or emit an assumption-labeled draft)*.
- **Minor** *(easily reversible defaults)*: State the assumption and proceed.
- Batch 1–5 independent questions with a **recommended default** *(`CORE.md` `Priority` + `Cost efficiency`)*; ask dependent follow-ups one at a time.

## Step 2: Plan / Spec / Options
- Start simple, measurable, and cost-proportional; surface material cost-vs-quality trade-offs when options differ significantly; use explicit types instead of scattered booleans; apply `gates/ux.md` when human-facing.
- **Options (0 edits)**: Compare N options with trade-offs, assumptions, and a recommended default.
- **Medium**: 3–5 bullets *(approach, affected units/callers, verification, edge cases)*; proceed unless blocked.
- **High**: Confirm the goal; output design, affected callers/contracts, rollback risk, ordered slices *(greenfield software: build/test/lint foundations first; single-change High plans: compact impact, safety/rollback, and verification)*, verification plan, and trade-offs. Wait for approval *(unless already approved via Step 2 override)*.
- **Spec (0 edits)**: UX/wireframes if human-facing, trade-offs, plus architecture, contracts, and failure/recovery semantics when technical. Note assumptions and open decisions; 0 edits.

## Exit
- Blocking ambiguities resolved *(exempt for options mode or assumption-labeled draft specs)*; required plan, spec, or options delivered *(wait if High; 0 edits for options/specs)*.

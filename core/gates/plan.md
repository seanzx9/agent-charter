# Plan Gate
- **Trigger**: Medium or High tasks, design/spec tasks, or options/brainstorming.
- **Blocked until**: Blocking ambiguities and any pre-edit proposals are resolved *(except options mode or assumption-labeled draft specs)*.

## Step 1: Interrogate (Skip If Explicit or Options Mode)
- Inspect available source/config first; merge `CORE.md` Step 4 UX questions, requirement questions, and any upfront pre-edit proposals into **one** batch.
- **Blocking** *(core requirements, material UX, contracts, security, architecture, critical sizing/cost constraints)*: STOP and ask *(options mode responds immediately; broad specs may ask or emit an assumption-labeled draft)*.
- **Minor** *(easily reversible defaults)*: State the assumption and proceed.
- Batch 1–5 independent questions with a **recommended default** *(`CORE.md` `Priority` + `Cost efficiency`)*; ask dependent follow-ups one at a time.

## Step 2: Plan / Spec / Options
- Start simple, measurable, and cost-proportional; surface material cost-vs-quality trade-offs when options differ significantly; use explicit types instead of scattered booleans; apply `gates/ux.md` when human-facing.
- **Pre-edit proposals (optional)**: Before implementing, check whether 1–3 concrete, proportional upgrades to UX, performance, structure, or architecture would improve the product more cleanly now than later *(skip if none genuinely stand out, or if the user requested exact scope only)*. Present each with benefit, trade-off/scope, and a recommendation, bundled with any Step 1 questions or High plan approval so you pause at most once. If an adopted upgrade raises the Risk Tier, upgrade the plan accordingly.
- **Options (0 edits)**: Compare N options *(including a higher-leverage UX, performance, or architectural option when trade-offs warrant)* with trade-offs, assumptions, and a recommended default.
- **Medium**: 3–5 bullets *(approach, affected units/callers, verification, edge cases)*; if pitching pre-edit proposals, pause once so the user can pick which *(if any)* to fold in, otherwise proceed unless blocked.
- **High**: Confirm the goal; output design, affected callers/contracts, rollback risk, ordered slices *(greenfield software: build/test/lint foundations first; single-change High plans: compact impact, safety/rollback, and verification)*, verification plan, trade-offs, and any optional pre-edit proposals. Wait for approval *(unless already approved via Step 2 override)*.
- **Spec (0 edits)**: UX/wireframes if human-facing, trade-offs, plus architecture, contracts, and failure/recovery semantics when technical. Note assumptions and open decisions; 0 edits.

## Exit
- Blocking ambiguities and any pre-edit proposals resolved *(exempt for options mode or assumption-labeled draft specs)*; required plan, spec, or options delivered *(wait if High or pitching pre-edit proposals; 0 edits for options/specs)*.

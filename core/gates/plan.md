# Plan Gate
- **Trigger**: Medium or High tasks, design/spec tasks, or options/brainstorming.
- **Blocked until**: Required Step 1 interrogation and any pre-edit proposals are resolved *(exempt for options mode or user-requested assumption-labeled draft specs)*.

## Step 1: Interrogate *(Skip If Options Mode, or Explicit Medium Task)*
- **Explore before asking**: Never ask a question that can be answered by inspecting the codebase, config, or environment; explore them first.
- **One question at a time**: Ask **one** question per turn *(folding in `CORE.md` Step 4 UX questions)* with a **recommended default** *(`CORE.md` `Priority` + `Cost efficiency`)*. Resolve dependencies between decisions in order so each answer guides the next.
- **High & Design/Spec**: Relentlessly interview the user about every unresolved aspect of the plan until shared understanding is reached. Walk every branch of the decision tree *(goals, UX, contracts, architecture, failure/recovery, security, sizing/cost)* and resolve dependent choices one by one before writing the plan or spec *(skip only decisions already settled by the user, codebase, or environment, or when the user explicitly requests an assumption-labeled draft)*.
- **Medium**: Walk unresolved ambiguities or branches that affect behavior, UX, contracts, security, architecture, or critical sizing/cost one question at a time; state minor reversible defaults and proceed *(skip if requirements are already explicit)*.

## Step 2: Plan / Spec / Options
- Start simple, measurable, and cost-proportional; surface material cost-vs-quality trade-offs when options differ significantly; use explicit types instead of scattered booleans; apply `gates/ux.md` when human-facing.
- **Pre-edit proposals (optional)**: Before implementing, check whether 1–3 concrete, proportional upgrades to UX, performance, structure, or architecture would improve the product more cleanly now than later *(skip if none genuinely stand out, or if the user requested exact scope only)*. Present each with benefit, trade-off/scope, and a recommendation *(alongside High plan approval, or as a single pause before editing on Medium tasks)*. If an adopted upgrade raises the Risk Tier or opens new design branches, upgrade the plan and resolve them in Step 1.
- **Options (0 edits)**: Compare N options *(including a higher-leverage UX, performance, or architectural option when trade-offs warrant)* with trade-offs, assumptions, and a recommended default.
- **Medium**: 3–5 bullets *(approach, affected units/callers, verification, edge cases)*; if pitching pre-edit proposals, pause once so the user can pick which *(if any)* to fold in, otherwise proceed unless blocked.
- **High**: Confirm the goal; output design, affected callers/contracts, rollback risk, ordered slices *(greenfield software: build/test/lint foundations first; single-change High plans: compact impact, safety/rollback, and verification)*, verification plan, trade-offs, and any optional pre-edit proposals. Wait for approval *(unless already approved via Step 2 override)*.
- **Spec (0 edits)**: UX/wireframes if human-facing, trade-offs, plus architecture, contracts, and failure/recovery semantics when technical. Record resolved decisions *(plus explicit assumptions if the user requested a draft)*; 0 edits.

## Exit
- Unresolved decision branches *(High/Spec)*, blocking ambiguities *(Medium)*, and any pre-edit proposals resolved *(exempt for options mode or user-requested draft specs)*; required plan, spec, or options delivered *(wait if High or pitching pre-edit proposals; 0 edits for options/specs)*.

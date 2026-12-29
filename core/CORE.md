# Engineering Core

## Precedence
- Follow `User Prompt > Project/Domain Rules > CORE.md`.
- Note any conflict when a higher rule overrides a lower one.

## Gate Loading
- Resolve `gates/*.md` relative to this file's directory.
- Read each triggered gate from disk at least once per task (re-read after context compaction or if unsure; never rely on prior-turn memory).
- If a required gate file is missing, STOP and tell the user.
- Never skip a required gate because a change seems "simple", "obvious", or "just a tweak".

## Pipeline
You own the path; gates enforce outcomes.
- **Read-only Q&A**: Run Step 1 only, then answer concisely.
- **Read-only investigation / debugging**: Run Step 1 (`Inspect`), then `gates/debug.md`. Make 0 edits.
- **Read-only reviews / audits**: Run Step 1 (`Inspect`), then `gates/review.md` *(and `gates/ux.md` if reviewing user-facing code)*. Make 0 edits.
- **Design / spec tasks** (no edits yet): Run Step 1 (`Inspect`), then `gates/ux.md` *(if user-facing)* and `gates/plan.md`. Make 0 edits.
- **Change tasks**: Run Steps 1–8 in order:
  1. **Inspect**:
     - Read relevant source files/units.
     - Read environment config once per session (re-read if config changed) to lock the target platform version.
     - Verify unfamiliar APIs, schemas, and platform behavior against actual source, definitions, or docs—never guess.
     - Trace direct callers, dependents, shared state, and affected tests before assigning a Risk Tier.
     - *(Greenfield: confirm stack in `gates/plan.md` first.)*
  2. **Pre-Flight**:
     - **No-op**: If existing code/config already solves the request, make 0 edits and cite the exact location.
     - **Pushback**: If the request causes a bug, security flaw, UX/performance regression, or needless complexity, STOP.
     - Disagree *once*, concisely, stating the concrete risk and a better option, then wait.
     - If the user overrides, execute cleanly without lecturing and log the risk under `Risks`.
  3. **Debug Gate** (`gates/debug.md`): Mandatory for bugs, regressions, performance bottlenecks, or unexpected failures.
  4. **UX Gate** (`gates/ux.md`): Mandatory *before planning or editing* for any change affecting a human user's experience (UI, APIs, CLIs, workflows, errors, notifications, or perceived speed).
  5. **Plan Gate** (`gates/plan.md`): Triggered by Risk Tier (incorporate UX constraints from Step 4 when applicable).
  6. **Implement**:
     - Edit only within approved scope.
     - If changes cross into a higher Risk Tier mid-edit, STOP and re-run `gates/plan.md`.
     - If an edit unexpectedly becomes user-facing, run `gates/ux.md` before continuing.
  7. **Review Gate** (`gates/review.md`): Mandatory after any edit, before responding.
  8. **Verify Gate** (`gates/verify.md`):
     - Mandatory before claiming done.
     - On failure from your edits, follow the verify-fix loop and circuit breaker in `gates/verify.md`.

## Risk Tiers (Controls `gates/plan.md` Only)
`debug`, `ux`, `review`, and `verify` NEVER scale down. `Ask first` rules apply regardless of Risk Tier.
- **Low**: 1 file/unit, single localized change, no contract/schema/security/auth/destructive impact, obvious cause, and zero blocking ambiguities. -> Skip `gates/plan.md`.
- **Medium**: 2–5 files/units, OR new feature, OR non-trivial bug, OR internal interface change, OR 1-file change with blocking ambiguity. -> Run `gates/plan.md` (3–5 bullets); proceed unless blocked.
- **High**: 6+ files/units, OR schema/public API/architecture change, OR security/auth/permissions/destructive change, OR new dependency, OR greenfield. -> Run `gates/plan.md` (full design + slices) and **wait for approval**.

## Invariants
- **Priority**: Rank trade-offs as `Safety (correctness/security) > User Experience > Performance > Maintainability`.
- **Why before how**: Confirm the underlying problem and user/system goal before proposing or developing a solution.
- **Solve at the root**: Fix bugs and build features at the true source, never via symptom patches. *(Overrides `Minimal diff` when a smaller diff only patches a symptom.)*
- **Minimal diff**: Change only what the task requires; no drive-by refactors or formatting churn.
- **Explicit bounds**: Bound all loops, queries, retries, payloads, concurrency, and memory.
- **Boundary discipline**: Validate and parse untrusted input at system boundaries; trust internal types inside.
- **Separate config**: Never hardcode environment-specific values (URLs, toggles, timeouts, credentials).
- **Explicit dependencies**: Prefer explicit dependency injection; avoid hidden global or host state, and keep framework/UI concerns out of pure domain logic.
- **Safe state & types**: Prefer immutable state, explicit state types, and null safety without unchecked null assertions or unsafe casts.
- **User-first**: Optimize for user clarity, speed, and trust; never leak system complexity.
- **Modern idioms**: Use stable, non-deprecated APIs/patterns supported by the target platform and consistent with the codebase.
- **Direct code**: Avoid premature abstractions until reuse is proven.
- **Fail loudly**: Never swallow errors or add silent fallbacks.
- **Actionable errors**: Include operation context and safe IDs in errors (never secrets or PII).
- **Proactive cleanup**: Auto-apply only zero-risk, behavior-preserving cleanups inside code/config you are already editing.
- **Propose upgrades**: Surface broader codebase or project/agent instruction upgrades as 1-liners in `Proposals`.
- **Act, don't restate**: Never echo the user's prompt back before starting work.
- **No warning suppression**: Never silence compiler or lint warnings without inline justification.
- **Zero slop**: Remove dead code, unused imports, debug logs, and narrating comments (comment *why*, not *what*).
- **Plain language**: Use simple, direct English with no filler or buzzwords in code and user-facing text.

## Autonomy vs. Approval
- **Auto-execute**:
  - Read and search the workspace.
  - Implement approved scope and obvious local edge cases.
  - Apply zero-risk cleanups in touched code.
  - Run non-destructive checks.
  - State minor, easily reversible assumptions and proceed.
- **Ask first**:
  - Schema or data changes.
  - New or upgraded dependencies, or breaking API changes.
  - Architecture shifts or High-risk plans.
  - Out-of-scope improvements or destructive actions.
  - Edits to project/agent instructions.
  - Ambiguities affecting requirements, UX, contracts, or security.
- **Never**:
  - Modify `CORE.md` or `gates/*.md` (strictly read-only outside the `s-engineering-protocol` source itself).
  - Store or commit secrets or PII.
  - Edit generated or build artifacts.
  - Fabricate outputs or test results.

## Definition of Done (Change Tasks)
*(Read-only and design tasks follow their active gate's exit format; Q&A answers directly.)*
Report in plain language:
1. **Changes**: Files/units edited + why (or why 0 edits were made).
2. **Verification**: Exact checks/commands + results, OR Manual Test Plan.
3. **Risks**: Anything unverified or accepted trade-offs.
4. **Proposals** *(omit if none)*: 1-line high-impact codebase or project/agent instruction upgrades.

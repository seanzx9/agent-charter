# agent-charter

A stack-agnostic set of engineering principles for AI agents.

## How It Works

- **Precedence:** `CORE.md` non-overridable boundaries apply first (`Autonomy → Never` rules, `Ask first` confirmation for irreversible live destruction, and safe-by-default guards on offline destructive scripts/tools). Otherwise: `User Prompt > Project Rules & Skills > Developer Global Config > CORE.md` *(after Step 2 pushback when triggered; non-routine overrides are logged in `Risks`, and a single chat override does not satisfy a project rule requiring independent owner or compliance sign-off)*.
- **Change pipeline:** `Inspect → Pre-Flight → [Debug] → [UX] → [Plan] → Implement → Review → Verify` *(bracketed gates run only when triggered; every triggered gate file must exist before editing, running live actions, or completing a gate-driven read-only route)*.
- **Risk-scaled planning:** Small localized edits skip planning; medium work outlines a short plan and resolves blocking ambiguities one question at a time; high-risk work *(e.g., breaking contracts, architecture or security-model changes, production config, major upgrades, or irreversible live actions)* and specs explore code and environment first, walk every unresolved decision branch one question at a time with recommendations, and wait for approval. Isolated `Prototype / spike` work skips full checklists only outside protected production paths, storage/hardware regions, and live state.
- **Proactive proposals:** Before implementing features or meaningful changes, agents surface 1–3 concrete, high-impact UX, performance, structural, or architectural upgrades for review before editing *(never implemented unasked; skipped when nothing high-impact applies)*.
- **Push to proven limits:** On optimization, review, or stretch goals, agents sweep the full target scope within safety and approval bounds instead of stopping at the first small win, and prove the exact technical or scope ceiling when an aggressive target cannot be met safely.
- **Plain writing:** All output *(responses, docs, UI copy, comments, commit text)* leads with the point and cuts filler, hype, and common AI writing patterns. Project style rules *(terminology, casing, tone)* override.
- **Bounded verification:** Changes require passing applicable automated checks *(fixing broken code rather than weakening valid tests)* plus a Manual Test Plan for unautomated or non-local behavior. New tests target distinct, reachable behaviors *(no duplicate branch coverage or impossible/tautological cases)*, and edit loops run the narrowest affected checks first. User-waived unrun checks are logged as `"Skipped by user request"` in `Risks` *(never used to excuse already-failed correctness or security tests)*. Failed edit checks retry with bounded loops *(pivot after 2 same-error failures; stop at 3 same-error failures, oscillation, 7 total fix-attempt loops, or an environment blocker)*.
- **Subagent delegation:** Parent agents propagate `CORE.md` and applicable `gates/*.md` *(or inline governing constraints for sandboxed subagents)*, keep planning and `Ask first` approvals in the parent, and verify delegated diffs and check output directly before claiming done.

## Layering with Project Rules, Skills & Global Config

`agent-charter` provides the base engineering discipline. Project instructions, skills, and developer global configs layer on top without duplicating it.

| Layer | Owns | Precedence |
| :--- | :--- | :--- |
| **`CORE.md` non-overridable rules** | `Never` rules, `Ask first` confirmation for irreversible live destruction, and safe-by-default guards on offline destructive scripts/tools | Always enforced |
| **User Prompt** | Task-specific goals, trade-offs, and permitted post-pushback overrides *(logged in `Risks`)* | Highest *(within safety bounds)* |
| **Project Rules & Project Skills** | Repo `AGENTS.md`, directory-level `AGENTS.md`, tool root pointers, and repo-local skills *(stack, commands, architecture, domain/compliance rules, project style)* | Overrides global config and routine `CORE.md` defaults |
| **Developer Global Config & Global Skills** | User-wide `AGENTS.md`, editor/CLI rules, and personal skills *(Git/worktree hygiene, personal defaults when a repo defines none)* | Overrides routine `CORE.md` defaults; overridden by project rules |
| **`agent-charter` (`CORE.md` + `gates/*.md`)** | Universal engineering discipline *(pipeline, risk tiers, pushback, debugging, UX, review, verification, plain writing)* | Base floor |

### Project `AGENTS.md` and Tool Root Files
- Keep `AGENTS.md` at the repository root as the single place for project-specific stack, commands, architecture, compliance, and style rules.
- Prepend the `.agent-charter/CORE.md` bootstrap line at the top of `AGENTS.md` without removing existing rules.
- For monorepos or submodules, add directory-level `AGENTS.md` files to narrow or override root project rules for that subtree.
- Keep tool-specific root files *(such as `CLAUDE.md` or `GEMINI.md`)* as thin pointers (`Follow AGENTS.md in this repository root.`) so instructions stay in one place.
- Never edit deployed `.agent-charter/` files inside a target project to add stack or team rules; put those in `AGENTS.md` or project skills.

### Skills (Project and Global)
- **Division of responsibility:** Skills define *how to run a specific tool, API, or domain workflow*; `agent-charter` governs *engineering rigor around it* *(inspect before acting, push back on hazards, review diffs, verify with real evidence, never fabricate output)*.
- **Conflict resolution:** Project skills override global skills when both cover the same workflow. Skill-specific procedures and output formats override routine `CORE.md` defaults, while `CORE.md`'s non-overridable boundaries and verification evidence rules still apply.

### Developer Global Agent Configurations
- **Keep global rules project-overridable:** Put cross-project personal workflows *(such as Git/worktree cleanup or default stack idioms)* in your global config, and state explicitly that workspace or directory-level `AGENTS.md` overrides global rules.
- **Do not copy `CORE.md` into global config:** Inline copies go stale and break relative `gates/*.md` resolution.
- **Do not target the repo root or `maint/`:** Point project and global configs strictly at `.agent-charter/CORE.md` or `<path-to-agent-charter>/core/CORE.md`. Ignore `maint/` in downstream projects; it contains maintainer-only audit data, not project policy.
- **Choose how to wire `agent-charter` globally:**
  - **Per-project deployment** *(recommended for teams, CI, and sandboxed agents)*: Deploy `.agent-charter/` into each repo via `sync.ps1` / `sync.sh` and reference it from each project's `AGENTS.md`. If your global config also references `.agent-charter/CORE.md`, only use an unconditional `STOP if missing` rule when every repo you open deploys `.agent-charter/`. Otherwise, make the global reference conditional *(read `.agent-charter/CORE.md` if present in the workspace, or fall back to a local checkout)* so unmanaged repos still run.
  - **Single local checkout** *(personal multi-repo fallback)*: Point your global config at `<path-to-agent-charter>/core/CORE.md`. Because `CORE.md` resolves `gates/*.md` relative to itself, any repo inherits the charter without per-repo files. Use per-project `copy` mode instead for teammates, CI, or sandboxed agents that block file reads outside the workspace.

### Subagents, Worktrees & Context Compaction
- **Isolated worktrees and clones:** Untracked `.agent-charter/` directories *(default `copy` or `link` mode excluded via `.git/info/exclude`)* are not copied into fresh Git worktrees or clones created for branches or subagents. Projects that rely on worktree-backed subagents should either track `.agent-charter/` (`-Track` / `--track` in `copy` mode), configure a single local checkout in global config, or re-run `sync.ps1` / `sync.sh` in worktree-creation hooks.
- **Harness hooks and session hygiene:** Markdown rules stay harness-agnostic and cannot force re-injection if a runtime evicts instructions or spawns isolated subagents without reading `AGENTS.md`. Where your harness supports lifecycle hooks or subagent templates, wire a subagent-start hook to inject the `.agent-charter/CORE.md` bootstrap line and a post-compaction hook to reload or remind on `CORE.md`. When hooks are unavailable, include the `.agent-charter/CORE.md` and applicable `gates/*.md` read instruction *(or inline governing constraints for sandboxed subagents)* directly in each subagent brief, and start a fresh session after an approved plan or spec rather than running past the context window.

## Scope & Guardrails

Follow these boundaries whenever maintaining or modifying this core.

**Meant to do:**
- Enforce universal, stack-agnostic engineering discipline across any codebase *(such as problem-first thinking, root-cause fixes, explicit resource bounds, cost-proportional choices, input/secret safety, clear error recovery, proactive pre-edit proposals, thoroughness to proven limits, user-first UX, plain and specific writing, and minimal diffs)*.
- Route all common engineering work under one proportional pipeline, from quick Q&A, docs, and isolated prototypes to full changes, debugging, design specs, and read-only audits.
- Keep always-on context small (`CORE.md`) and move phase-specific rigor into on-demand gates (`plan`, `debug`, `ux`, `review`, `verify`, `writing`) loaded only when triggered *(stopping if any triggered gate file is missing)*.
- Scale upfront planning with risk while keeping safety, review, deprecation hygiene, and evidence-based verification non-negotiable *(with bounded retry loops and manual fallbacks when automation is unavailable)*.
- Deploy cleanly into both open Git repos (`link`) and closed or air-gapped workspaces (`copy`) without polluting project `.gitignore` files.

**Not meant to do:**
- Contain programming-language, framework, tooling, or domain-specific rules *(those belong in each project's `AGENTS.md` or local skills)*.
- Accumulate narrow scenario patches or tool jargon. When a real gap surfaces, generalize it into a universal principle instead of adding a one-off exception.
- Couple to any specific IDE, model, or agent harness *(rules must work across flagship models, smaller subagents when delegating with model choice, and any tool that reads Markdown)*.
- Define product requirements, architecture choices, or business logic *(governs how engineering work is done, not what to build)*.
- Be modified on the fly inside target projects *(deployed `.agent-charter/` folders stay read-only to prevent drift; changes belong in this source repo, maintained by the repo owner, or in a separate fork for custom variants)*.

## Structure

```text
agent-charter/
├── core/
│   ├── CORE.md          # Always-loaded principles
│   └── gates/           # On-demand gates (plan, debug, ux, review, verify, writing)
├── adapters/
│   ├── AGENTS.md.tpl    # Starter project AGENTS.md
│   ├── sync.ps1         # Windows deployer
│   └── sync.sh          # macOS / Linux / WSL / Git Bash deployer
├── maint/
│   └── AUDIT.md         # Maintainer-only data audit & self-edit protocol (export-ignored)
└── scripts/
    └── check-charter.sh # Repo self-check script (export-ignored)
```

---

## Setup

Copy this prompt into your AI agent from inside the target project *(in a closed/air-gapped workspace, replace the URL with your local path to `agent-charter`)*:

```text
Import https://github.com/seanzx9/agent-charter into this project by following the "Agent instructions" under Setup in its README.
```

**Agent instructions:**
1. **Locate source (`<charter-dir>`):** If the user provided a local `agent-charter` path, use it. Otherwise clone the URL to a temp directory outside `<project-root>` (`git clone --depth 1 <url> <temp-dir>`, never inside the target project) and delete `<temp-dir>` after Step 2 *(or reuse a known clean local checkout after `git pull --ff-only`)*. If neither a local path nor network/Git clone is available, STOP and ask the user for a local path *(never reconstruct `.agent-charter/` from memory)*.
2. **Deploy `.agent-charter/` into `<project-root>`** *(repo root, or workspace root if not a Git repo)*:
   - Windows (PowerShell): `powershell -ExecutionPolicy Bypass -File "<charter-dir>/adapters/sync.ps1" -TargetDir "<project-root>" -Mode copy -InitAgentsMd`
   - macOS / Linux / WSL / Git Bash: `bash "<charter-dir>/adapters/sync.sh" --target "<project-root>" --mode copy --init-agents-md`
   - Use `copy` mode by default; pass `link` or `-Track` / `--track` only if explicitly requested.
   - *Fallback if scripts cannot run:* Remove any existing `.agent-charter/` *(clearing read-only attributes first)*, copy `<charter-dir>/core/` into `<project-root>/.agent-charter/`, copy `<charter-dir>/adapters/AGENTS.md.tpl` to `<project-root>/AGENTS.md` if missing, and *(when in a Git repo and not tracking `.agent-charter/`)* append `.agent-charter/` to the path returned by `git rev-parse --git-path info/exclude` if not already listed.
3. **Wire `AGENTS.md`:**
   - If `AGENTS.md` already exists and does not yet reference `.agent-charter/CORE.md`, add this line at the top *(after any YAML frontmatter or top heading)* without removing or rewriting existing rules:
     ```markdown
     Before taking any action, and again after context compaction or whenever its full text is no longer in context, read and follow `.agent-charter/CORE.md` (if missing, STOP and tell the user).
     ```
   - If `AGENTS.md` was newly created, fill in stack, build, test, and lint commands verified from the project's config files *(leave unverified entries as comments rather than guessing)*.
4. **Wire tool-specific root files (if needed):** If another tool-specific root instruction file *(such as `CLAUDE.md` or `GEMINI.md`)* already exists and does not yet reference `AGENTS.md`, add `Follow AGENTS.md in this repository root.` at the top *(after any YAML frontmatter)* without removing existing content. If your active tool requires a specific root file instead of reading `AGENTS.md` directly and none exists, create a 1-line file with that line.
5. **Verify and stop cleanly:** Confirm `.agent-charter/CORE.md` and all `.agent-charter/gates/*.md` files exist, any temp clone is deleted, and *(when in a Git repo and not tracking `.agent-charter/`)* `git check-ignore -v .agent-charter/` matches `info/exclude`. Do not edit `.agent-charter/`, modify `.gitignore`, or commit unless asked.

<details>
<summary>Manual or script setup (without an AI agent)</summary>

1. **Get `agent-charter`:** Clone `https://github.com/seanzx9/agent-charter.git` (or copy/unzip it into a closed workspace).
2. **Deploy into your project** from inside `agent-charter` (**Copy mode** works in any environment, including closed or sandboxed workspaces):
   ```powershell
   # Windows (PowerShell)
   powershell -ExecutionPolicy Bypass -File .\adapters\sync.ps1 -TargetDir "C:\path\to\your-project" -Mode copy -InitAgentsMd
   ```
   ```bash
   # macOS / Linux / WSL / Git Bash (Bash)
   bash ./adapters/sync.sh --target "/path/to/your-project" --mode copy --init-agents-md
   ```
   - **Live Link (open local repos only):** Replace `copy` with `link`. *(Switch to `copy` if a sandbox or container blocks `.agent-charter/`.)*
   - **Manual Copy (no scripts):** Copy `agent-charter/core/` into `<your-project>/.agent-charter/`, add `.agent-charter/` to the path returned by `git rev-parse --git-path info/exclude` *(when in a Git repo)*, and copy `adapters/AGENTS.md.tpl` to `AGENTS.md` if missing.
   - **Git:** Both scripts automatically add `.agent-charter/` to `.git/info/exclude` (local-only, zero `.gitignore` diff) so it is never accidentally committed *(in linked Git worktrees, Git resolves this to the repository's shared common `info/exclude`)*. Pass `-Track` / `--track` with copy mode only if you intentionally want to commit `.agent-charter/` *(if previously excluded, remove `.agent-charter/` from `info/exclude` manually)*.
3. **Wire up `AGENTS.md`:** If you already had an `AGENTS.md`, paste the bootstrap line from Step 3 above at the top *(after any YAML frontmatter or top heading)*. If newly created, fill in your stack and commands. If your tool reads another root file *(such as `CLAUDE.md` or `GEMINI.md`)*, create a 1-line file containing `Follow AGENTS.md in this repository root.`

</details>

---

## Updating

Copy this prompt into your AI agent from inside the target project *(in a closed/air-gapped workspace, replace the URL with your local path to `agent-charter`)*:

```text
Update `.agent-charter/` in this project from https://github.com/seanzx9/agent-charter by following the "Agent instructions" under Updating in its README.
```

**Agent instructions:**
1. **Inspect current state:** Record `source_commit` from `.agent-charter/.sync-meta` if present. In a Git repo, check whether `.agent-charter/` is tracked (`git ls-files .agent-charter/` is non-empty).
2. **Link mode (`.agent-charter/` is a symlink or Windows directory junction):** Resolve the linked `agent-charter` repo root and record its current `HEAD` commit (`git rev-parse --short HEAD`). If that repo is clean and has an upstream branch, run `git pull --ff-only`; if it has uncommitted changes, a detached `HEAD`, or no upstream, STOP and tell the user instead of modifying it. Then run Step 4.
3. **Copy mode (or missing `.agent-charter/`):**
   - Locate `<charter-dir>`: if the user provided a local `agent-charter` path, use it *(do not discard local edits; only run `git pull --ff-only` if clean with an upstream and pulling latest was requested)*. Otherwise clone the URL to a temp directory outside `<project-root>` (`git clone --depth 1 <url> <temp-dir>`, never inside the target project) and delete `<temp-dir>` after syncing *(or reuse a known clean local checkout after `git pull --ff-only`)*. If neither a local path nor network/Git clone is available, STOP and ask the user for a local path.
   - Run the deployer *(add `-Track` / `--track` only if `.agent-charter/` is already tracked in Git)*:
     - Windows (PowerShell): `powershell -ExecutionPolicy Bypass -File "<charter-dir>/adapters/sync.ps1" -TargetDir "<project-root>" -Mode copy`
     - macOS / Linux / WSL / Git Bash: `bash "<charter-dir>/adapters/sync.sh" --target "<project-root>" --mode copy`
   - *Fallback if scripts cannot run:* Remove existing `.agent-charter/` *(clearing read-only attributes first so stale gates are not left behind)* and copy `<charter-dir>/core/` into `<project-root>/.agent-charter/`.
4. **Verify and report:** Confirm `.agent-charter/CORE.md` and all `.agent-charter/gates/*.md` files exist and any temp clone is deleted. Leave `AGENTS.md` untouched *(if `AGENTS.md` is missing, does not reference `.agent-charter/CORE.md`, or has an outdated bootstrap line missing the post-compaction re-read clause, note it in your reply instead of editing unasked)*. Report the old vs. new commit *(if available)*, and do not commit unless asked.

<details>
<summary>Manual or script update (without an AI agent)</summary>

- **Copy mode:** Re-run the `sync.ps1` / `sync.sh` copy command from Setup *(include `-Track` / `--track` if `.agent-charter/` is tracked in Git)*. Your `AGENTS.md` is never overwritten.
- **Link mode:** Run `git pull --ff-only` inside `agent-charter`.
- **Manual Copy:** Remove `<your-project>/.agent-charter/` *(clearing read-only attributes first)* and copy the latest `agent-charter/core/` folder into its place.

</details>

---

## Credits

The writing gate adapts patterns from [no-ai-slop](https://github.com/petergyang/no-ai-slop) by Peter Yang (MIT).

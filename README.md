# agent-charter

A stack-agnostic set of engineering principles for AI agents.

## How It Works

- **Precedence:** `User Prompt > Project AGENTS.md > CORE.md` *(hard safety and integrity rules in `Never` cannot be overridden)*.
- **Change pipeline:** `Inspect → Pre-Flight → [Debug] → [UX] → [Plan] → Implement → Review → Verify` *(bracketed gates run only when triggered)*.
- **Risk-scaled planning:** Small localized edits skip planning; medium work outlines a short plan and resolves ambiguities one question at a time; high-risk work *(e.g., breaking contracts, architecture or security-model changes, production config, major upgrades, or irreversible live actions)* and specs explore code and environment first, walk every unresolved decision branch one question at a time with recommendations, and wait for approval.
- **Proactive proposals:** Before implementing features or meaningful changes, agents surface 1–3 concrete, high-impact UX, performance, structural, or architectural upgrades for review before editing *(never implemented unasked; skipped when nothing high-impact applies)*.
- **Push to proven limits:** On optimization, review, or stretch goals, agents sweep the full target scope within safety and approval bounds instead of stopping at the first small win, and prove the exact technical or scope ceiling when an aggressive target cannot be met safely.
- **Plain writing:** All output *(responses, docs, UI copy, comments, commit text)* leads with the point and cuts filler, hype, and common AI writing patterns. Project style rules *(terminology, casing, tone)* override.
- **Bounded verification:** Changes require passing applicable checks, plus a Manual Test Plan for unautomated or non-local behavior. Failed checks retry automatically and stop if the agent gets stuck, oscillates, or hits an environment blocker.

## Scope & Guardrails

Follow these boundaries whenever maintaining or modifying this core.

**Meant to do:**
- Enforce universal, stack-agnostic engineering discipline across any codebase *(such as problem-first thinking, root-cause fixes, explicit resource bounds, cost-proportional choices, input/secret safety, clear error recovery, proactive pre-edit proposals, thoroughness to proven limits, user-first UX, plain and specific writing, and minimal diffs)*.
- Route all common engineering work under one proportional pipeline, from quick Q&A, docs, and isolated prototypes to full changes, debugging, design specs, and read-only audits.
- Keep always-on context small (`CORE.md`) and move phase-specific rigor into on-demand gates (`plan`, `debug`, `ux`, `review`, `verify`, `writing`) loaded only when triggered.
- Scale upfront planning with risk while keeping safety, review, and evidence-based verification non-negotiable *(with bounded retry loops and manual fallbacks when automation is unavailable)*.
- Deploy cleanly into both open Git repos (`link`) and closed or air-gapped workspaces (`copy`) without polluting project `.gitignore` files.

**Not meant to do:**
- Contain programming-language, framework, tooling, or domain-specific rules *(those belong in each project's `AGENTS.md` or local skills)*.
- Accumulate narrow scenario patches or tool jargon. When a real gap surfaces, generalize it into a universal principle instead of adding a one-off exception.
- Couple to any specific IDE, model, or agent harness *(rules must work across flagship models, smaller subagents, and any tool that reads Markdown)*.
- Define product requirements, architecture choices, or business logic *(governs how engineering work is done, not what to build)*.
- Be modified on the fly inside target projects *(deployed `.agent-charter/` folders stay read-only to prevent drift; changes belong in this source repo, maintained by the repo owner, or in a separate fork for custom variants)*.

## Structure

```text
agent-charter/
├── core/
│   ├── CORE.md          # Always-loaded principles
│   └── gates/           # On-demand gates (plan, debug, ux, review, verify, writing)
└── adapters/
    ├── AGENTS.md.tpl    # Starter project AGENTS.md
    ├── sync.ps1         # Windows deployer
    └── sync.sh          # macOS / Linux / WSL deployer
```

---

## Setup

Copy this prompt into your AI agent from inside the target project *(in a closed/air-gapped workspace, replace the URL with your local path to `agent-charter`)*:

```text
Import https://github.com/seanzx9/agent-charter into this project by following the "Agent instructions" under Setup in its README.
```

**Agent instructions:**
1. Reuse a local `agent-charter` folder if present; otherwise clone it to a temp directory (never inside the target project) and delete the temp clone after syncing.
2. Run `powershell -ExecutionPolicy Bypass -File adapters/sync.ps1 -TargetDir "<project-root>" -Mode copy -InitAgentsMd` on Windows or `adapters/sync.sh --target "<project-root>" --mode copy --init-agents-md` on macOS/Linux/WSL. *(This also adds `.agent-charter/` to `.git/info/exclude` so it won't be committed accidentally. If scripts cannot run, copy `core/` into `.agent-charter/`, add `.agent-charter/` to `.git/info/exclude`, and copy `adapters/AGENTS.md.tpl` to `AGENTS.md` if missing.)*
3. If `AGENTS.md` already exists, prepend this line at the top without removing existing rules:
   ```markdown
   Before taking any action, read and follow `.agent-charter/CORE.md` (if missing, STOP and tell the user).
   ```
   If `AGENTS.md` was newly created, fill in stack, build, test, and lint commands from the project's config files.
4. If another tool-specific root instruction file (such as `CLAUDE.md` or `GEMINI.md`) already exists, prepend `Follow AGENTS.md in this repository root.` without overwriting existing content.
5. Verify `.agent-charter/CORE.md` and `.agent-charter/gates/*.md` exist and `.agent-charter/` is excluded in Git. Do not edit `.agent-charter/`, change `.gitignore`, or commit unless asked.

<details>
<summary>Manual or script setup (without an AI agent)</summary>

1. **Get `agent-charter`:** Clone `https://github.com/seanzx9/agent-charter.git` (or copy/unzip it into a closed workspace).
2. **Deploy into your project** from inside `agent-charter` (**Copy mode** works in any environment, including closed or sandboxed workspaces):
   ```powershell
   # Windows (PowerShell)
   powershell -ExecutionPolicy Bypass -File .\adapters\sync.ps1 -TargetDir "C:\path\to\your-project" -Mode copy -InitAgentsMd
   ```
   ```bash
   # macOS / Linux / WSL (Bash)
   ./adapters/sync.sh --target "/path/to/your-project" --mode copy --init-agents-md
   ```
   - **Live Link (open local repos only):** Replace `copy` with `link`. *(Switch to `copy` if a sandbox or container blocks `.agent-charter/`.)*
   - **Manual Copy (no scripts):** Copy `agent-charter/core/` into `<your-project>/.agent-charter/`, add `.agent-charter/` to `.git/info/exclude`, and copy `adapters/AGENTS.md.tpl` to `AGENTS.md` if missing.
   - **Git:** Both scripts automatically add `.agent-charter/` to `.git/info/exclude` (local-only, zero `.gitignore` diff) so it is never accidentally committed. Pass `-Track` / `--track` with copy mode only if you intentionally want to commit `.agent-charter/`.
3. **Wire up `AGENTS.md`:** If you already had an `AGENTS.md`, paste the bootstrap line from Step 3 above at the top. If newly created, fill in your stack and commands. If your tool reads another root file (such as `CLAUDE.md` or `GEMINI.md`), create a 1-line file containing `Follow AGENTS.md in this repository root.`

</details>

---

## Updating

Copy this prompt into your AI agent from inside the target project *(in a closed/air-gapped workspace, replace the URL with your local path to `agent-charter`)*:

```text
Update `.agent-charter/` in this project from https://github.com/seanzx9/agent-charter by following the "Agent instructions" under Updating in its README.
```

**Agent instructions:**
1. Record the current `source_commit` from `.agent-charter/.sync-meta` if present.
2. If `.agent-charter/` is a symlink or junction (link mode), run `git pull` inside the linked `agent-charter` repo and stop.
3. Otherwise (copy mode), use the provided or existing local `agent-charter` folder (running `git pull` if it is a Git checkout), or clone the latest `agent-charter` to a temp directory (never inside the target project). Run `powershell -ExecutionPolicy Bypass -File adapters/sync.ps1 -TargetDir "<project-root>" -Mode copy` or `adapters/sync.sh --target "<project-root>" --mode copy`, then delete any temp clone. *(If scripts cannot run, replace `.agent-charter/` with the latest `core/` folder.)*
4. Verify `.agent-charter/CORE.md` and `.agent-charter/gates/*.md` exist, leave `AGENTS.md` untouched, report the old vs. new `source_commit` (if available), and do not commit unless asked.

<details>
<summary>Manual or script update (without an AI agent)</summary>

- **Copy mode:** Re-run the `sync.ps1` / `sync.sh` copy command from Setup. Your `AGENTS.md` is never overwritten.
- **Link mode:** Run `git pull` inside `agent-charter`.
- **Manual Copy:** Replace `<your-project>/.agent-charter/` with the latest `agent-charter/core/` folder.

</details>

---

## Credits

The writing gate adapts patterns from [no-ai-slop](https://github.com/petergyang/no-ai-slop) by Peter Yang (MIT).

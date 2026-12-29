# s-engineering-protocol

A stack-agnostic set of engineering rules for AI coding agents. It keeps always-on rules in one small file (`CORE.md`) and loads phase-specific gates (`plan`, `debug`, `ux`, `review`, `verify`) only when needed.

## What It Covers

- **Project rules stay in your repo:** Precedence is `User Prompt > Project AGENTS.md > CORE.md`. Put language, framework, and repo rules in `AGENTS.md`; `.s-engineering-protocol/` stays read-only.
- **Change pipeline:** `Inspect → Pre-Flight → [Debug] → [UX] → [Plan] → Implement → Review → Verify` *(bracketed gates run only when triggered)*.
- **Read-only routes (0 edits):** Q&A, debugging (`debug`), reviews (`review` + `[ux]`), and specs (`[ux]` + `plan`) run without modifying files.
- **Risk-scaled planning:** Small localized edits skip planning; larger changes outline a short plan; high-risk work (architecture, schema, public API, security/auth, or destructive changes) waits for approval. Blocking ambiguities always pause to ask.
- **Bounded verification:** Changes require passing checks (or a Manual Test Plan when automation isn't available). Failed checks retry automatically and stop if the agent gets stuck, oscillates, or hits an environment blocker.

## Structure

```text
s-engineering-protocol/
├── core/
│   ├── CORE.md          # Always-loaded rules
│   └── gates/           # On-demand gates (plan, debug, ux, review, verify)
└── adapters/
    ├── AGENTS.md.tpl    # Starter project AGENTS.md
    ├── sync.ps1         # Windows deployer
    └── sync.sh          # macOS / Linux / WSL deployer
```

---

## Setup

Copy this prompt into your AI coding agent from inside the target project *(in a closed/air-gapped workspace, replace the URL with your local path to `s-engineering-protocol`)*:

```text
Import https://github.com/seanzx9/s-engineering-protocol into this project by following the "Agent instructions" under Setup in its README.
```

**Agent instructions:**
1. Reuse a local `s-engineering-protocol` folder if present; otherwise clone it to a temp directory (never inside the target project) and delete the temp clone after syncing.
2. Run `adapters/sync.ps1 -TargetDir "<project-root>" -Mode copy -InitAgentsMd` on Windows or `adapters/sync.sh --target "<project-root>" --mode copy --init-agents-md` on macOS/Linux/WSL. *(This also adds `.s-engineering-protocol/` to `.git/info/exclude` so it won't be committed accidentally. If scripts cannot run, copy `core/` into `.s-engineering-protocol/`, add `.s-engineering-protocol/` to `.git/info/exclude`, and copy `adapters/AGENTS.md.tpl` to `AGENTS.md` if missing.)*
3. If `AGENTS.md` already exists, prepend this line at the top without removing existing rules:
   ```markdown
   Before taking any action, read and follow `.s-engineering-protocol/CORE.md` (if missing, STOP and tell the user).
   ```
   If `AGENTS.md` was newly created, fill in stack, build, test, and lint commands from the project's config files.
4. If another tool-specific root instruction file (such as `CLAUDE.md` or `GEMINI.md`) already exists, prepend `Follow AGENTS.md in this repository root.` without overwriting existing content.
5. Verify `.s-engineering-protocol/CORE.md` and `.s-engineering-protocol/gates/*.md` exist and `.s-engineering-protocol/` is excluded in Git. Do not edit `.s-engineering-protocol/`, change `.gitignore`, or commit unless asked.

<details>
<summary>Manual or script setup (without an AI agent)</summary>

1. **Get `s-engineering-protocol`:** Clone `https://github.com/seanzx9/s-engineering-protocol.git` (or copy/unzip it into a closed workspace).
2. **Deploy into your project** from inside `s-engineering-protocol` (**Copy mode** works everywhere—open, closed, sandboxed, Docker, and WSL):
   ```powershell
   # Windows (PowerShell)
   .\adapters\sync.ps1 -TargetDir "C:\path\to\your-project" -Mode copy -InitAgentsMd
   ```
   ```bash
   # macOS / Linux / WSL (Bash)
   ./adapters/sync.sh --target "/path/to/your-project" --mode copy --init-agents-md
   ```
   - **Live Link (open local repos only):** Replace `copy` with `link`. *(Switch to `copy` if a sandbox or container blocks `.s-engineering-protocol/`.)*
   - **Manual Copy (no scripts):** Copy `s-engineering-protocol/core/` into `<your-project>/.s-engineering-protocol/`, add `.s-engineering-protocol/` to `.git/info/exclude`, and copy `adapters/AGENTS.md.tpl` to `AGENTS.md` if missing.
   - **Git:** Both scripts automatically add `.s-engineering-protocol/` to `.git/info/exclude` (local-only, zero `.gitignore` diff) so it is never accidentally committed. Pass `-Track` / `--track` with copy mode only if you intentionally want to commit `.s-engineering-protocol/`.
3. **Wire up `AGENTS.md`:** If you already had an `AGENTS.md`, paste the bootstrap line from Step 3 above at the top. If newly created, fill in your stack and commands. If your tool reads another root file (such as `CLAUDE.md` or `GEMINI.md`), create a 1-line file containing `Follow AGENTS.md in this repository root.`

</details>

---

## Updating

Copy this prompt into your AI coding agent from inside the target project *(in a closed/air-gapped workspace, replace the URL with your local path to `s-engineering-protocol`)*:

```text
Update `.s-engineering-protocol/` in this project from https://github.com/seanzx9/s-engineering-protocol by following the "Agent instructions" under Updating in its README.
```

**Agent instructions:**
1. Record the current `source_commit` from `.s-engineering-protocol/.sync-meta` if present.
2. If `.s-engineering-protocol/` is a symlink or junction (link mode), run `git pull` inside the linked `s-engineering-protocol` repo and stop.
3. Otherwise (copy mode), use the provided or existing local `s-engineering-protocol` folder (running `git pull` if it is a Git checkout), or clone the latest `s-engineering-protocol` to a temp directory (never inside the target project). Run `adapters/sync.ps1 -TargetDir "<project-root>" -Mode copy` or `adapters/sync.sh --target "<project-root>" --mode copy`, then delete any temp clone. *(If scripts cannot run, replace `.s-engineering-protocol/` with the latest `core/` folder.)*
4. Verify `.s-engineering-protocol/CORE.md` and `.s-engineering-protocol/gates/*.md` exist, leave `AGENTS.md` untouched, report the old vs. new `source_commit` (if available), and do not commit unless asked.

<details>
<summary>Manual or script update (without an AI agent)</summary>

- **Copy mode:** Re-run the `sync.ps1` / `sync.sh` copy command from Setup. Your `AGENTS.md` is never overwritten.
- **Link mode:** Run `git pull` inside `s-engineering-protocol`.
- **Manual Copy:** Replace `<your-project>/.s-engineering-protocol/` with the latest `s-engineering-protocol/core/` folder.

</details>

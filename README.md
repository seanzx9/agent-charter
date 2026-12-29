# s-protocol

A stack-agnostic set of engineering rules for AI coding agents. It keeps always-on rules in one small file (`CORE.md`) and loads phase-specific gates (`plan`, `debug`, `ux`, `review`, `verify`) only when needed.

## What It Covers

- **Project rules stay in your repo:** Precedence is `User Prompt > Project AGENTS.md > CORE.md`. Put language, framework, and repo rules in `AGENTS.md`; `.s-protocol/` stays read-only.
- **Change pipeline:** `Inspect → Pre-Flight → [Debug] → [UX] → [Plan] → Implement → Review → Verify` *(bracketed gates run only when triggered)*.
- **Read-only routes (0 edits):** Q&A, debugging (`debug`), reviews (`review` + `[ux]`), and specs (`[ux]` + `plan`) run without modifying files.
- **Risk-scaled planning:** Small localized edits skip planning; larger changes outline a short plan; high-risk work (architecture, schema, public API, security/auth, or destructive changes) waits for approval. Blocking ambiguities always pause to ask.
- **Bounded verification:** Changes require passing checks (or a Manual Test Plan when automation isn't available). Failed checks retry automatically and stop if the agent gets stuck, oscillates, or hits an environment blocker.

## Structure

```text
s-protocol/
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

Copy this prompt into your AI coding agent from inside the target project *(in a closed/air-gapped workspace, replace the URL with your local path to `s-protocol`)*:

```text
Import https://github.com/seanzx9/s-protocol into this project by following the "Agent instructions" under Setup in its README.
```

**Agent instructions:**
1. Reuse a local `s-protocol` folder if present; otherwise clone it to a temp directory (never inside the target project) and delete the temp clone after syncing.
2. Run `adapters/sync.ps1 -TargetDir "<project-root>" -Mode copy -InitAgentsMd` on Windows or `adapters/sync.sh --target "<project-root>" --mode copy --init-agents-md` on macOS/Linux/WSL. *(This also adds `.s-protocol/` to `.git/info/exclude` so it won't be committed accidentally. If scripts cannot run, copy `core/` into `.s-protocol/`, add `.s-protocol/` to `.git/info/exclude`, and copy `adapters/AGENTS.md.tpl` to `AGENTS.md` if missing.)*
3. If `AGENTS.md` already exists, prepend this line at the top without removing existing rules:
   ```markdown
   Before taking any action, read and follow `.s-protocol/CORE.md` (if missing, STOP and tell the user).
   ```
   If `AGENTS.md` was newly created, fill in stack, build, test, and lint commands from the project's config files.
4. If another tool-specific root instruction file (such as `CLAUDE.md` or `GEMINI.md`) already exists, prepend `Follow AGENTS.md in this repository root.` without overwriting existing content.
5. Verify `.s-protocol/CORE.md` and `.s-protocol/gates/*.md` exist and `.s-protocol/` is excluded in Git. Do not edit `.s-protocol/`, change `.gitignore`, or commit unless asked.

<details>
<summary>Manual or script setup (without an AI agent)</summary>

1. **Get `s-protocol`:** Clone `https://github.com/seanzx9/s-protocol.git` (or copy/unzip it into a closed workspace).
2. **Deploy into your project** from inside `s-protocol` (**Copy mode** works everywhere—open, closed, sandboxed, Docker, and WSL):
   ```powershell
   # Windows (PowerShell)
   .\adapters\sync.ps1 -TargetDir "C:\path\to\your-project" -Mode copy -InitAgentsMd
   ```
   ```bash
   # macOS / Linux / WSL (Bash)
   ./adapters/sync.sh --target "/path/to/your-project" --mode copy --init-agents-md
   ```
   - **Live Link (open local repos only):** Replace `copy` with `link`. *(Switch to `copy` if a sandbox or container blocks `.s-protocol/`.)*
   - **Manual Copy (no scripts):** Copy `s-protocol/core/` into `<your-project>/.s-protocol/`, add `.s-protocol/` to `.git/info/exclude`, and copy `adapters/AGENTS.md.tpl` to `AGENTS.md` if missing.
   - **Git:** Both scripts automatically add `.s-protocol/` to `.git/info/exclude` (local-only, zero `.gitignore` diff) so it is never accidentally committed. Pass `-Track` / `--track` with copy mode only if you intentionally want to commit `.s-protocol/`.
3. **Wire up `AGENTS.md`:** If you already had an `AGENTS.md`, paste the bootstrap line from Step 3 above at the top. If newly created, fill in your stack and commands. If your tool reads another root file (such as `CLAUDE.md` or `GEMINI.md`), create a 1-line file containing `Follow AGENTS.md in this repository root.`

</details>

---

## Updating

Copy this prompt into your AI coding agent from inside the target project *(in a closed/air-gapped workspace, replace the URL with your local path to `s-protocol`)*:

```text
Update `.s-protocol/` in this project from https://github.com/seanzx9/s-protocol by following the "Agent instructions" under Updating in its README.
```

**Agent instructions:**
1. Record the current `source_commit` from `.s-protocol/.sync-meta` if present.
2. If `.s-protocol/` is a symlink or junction (link mode), run `git pull` inside the linked `s-protocol` repo and stop.
3. Otherwise (copy mode), use the provided or existing local `s-protocol` folder (running `git pull` if it is a Git checkout), or clone the latest `s-protocol` to a temp directory (never inside the target project). Run `adapters/sync.ps1 -TargetDir "<project-root>" -Mode copy` or `adapters/sync.sh --target "<project-root>" --mode copy`, then delete any temp clone. *(If scripts cannot run, replace `.s-protocol/` with the latest `core/` folder.)*
4. Verify `.s-protocol/CORE.md` and `.s-protocol/gates/*.md` exist, leave `AGENTS.md` untouched, report the old vs. new `source_commit` (if available), and do not commit unless asked.

<details>
<summary>Manual or script update (without an AI agent)</summary>

- **Copy mode:** Re-run the `sync.ps1` / `sync.sh` copy command from Setup. Your `AGENTS.md` is never overwritten.
- **Link mode:** Run `git pull` inside `s-protocol`.
- **Manual Copy:** Replace `<your-project>/.s-protocol/` with the latest `s-protocol/core/` folder.

</details>

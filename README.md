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

### 1. Get `s-protocol`
- **Open machine:** `git clone https://github.com/seanzx9/s-protocol.git`
- **Closed / air-gapped workspace:** Copy or unzip `s-protocol` into your environment.

### 2. Add it to your project
Run from inside your `s-protocol` folder. **Copy mode is the default**—it works in open, closed, sandboxed, Docker, and WSL workspaces.

**Windows (PowerShell):**
```powershell
.\adapters\sync.ps1 -TargetDir "C:\path\to\your-project" -Mode copy -InitAgentsMd
```

**macOS / Linux / WSL (Bash):**
```bash
./adapters/sync.sh --target "/path/to/your-project" --mode copy --init-agents-md
```

This adds a read-only `.s-protocol/` folder to your project and creates a starter `AGENTS.md` if one does not exist. *(Commit `.s-protocol/` to share rules with teammates or containers, or add it to `.gitignore` to keep it local.)*

<details>
<summary>Other options: Live Link (auto-updates) or Manual Copy (no scripts)</summary>

- **Live Link (open local repos only):** Replace `copy` with `link` in Step 2 so `git pull` in `s-protocol` updates linked projects automatically. Add `.s-protocol/` to your global Git ignore file (`git config --global --get core.excludesfile`) to keep it out of commits. *(If a sandbox or container blocks `.s-protocol/`, use `copy` mode.)*
- **Manual Copy (no scripts allowed):** Copy `s-protocol/core/` into `<your-project>/.s-protocol/`, and copy `s-protocol/adapters/AGENTS.md.tpl` to `<your-project>/AGENTS.md` if you don't already have one.

</details>

### 3. Wire up your project's `AGENTS.md`
- **Already have an `AGENTS.md`?** Paste this line at the top:
  ```markdown
  Before taking any action, read and follow `.s-protocol/CORE.md` (if missing, STOP and tell the user).
  ```
- **Just created `AGENTS.md`?** Fill in your stack, build/test/lint commands, and project-specific rules.
- **Using a tool that reads another root file (such as `CLAUDE.md` or `GEMINI.md`)?** Create a 1-line file in your project root:
  ```markdown
  Follow `AGENTS.md` in this repository root.
  ```

## Importing with an AI Agent

You can also tell your AI agent: *"Import `https://github.com/seanzx9/s-protocol` into this project."*

**Instructions for the agent:**
1. Reuse a local `s-protocol` folder if present; otherwise clone it to a temp directory (never inside the target project) and delete the temp clone after syncing.
2. Run `adapters/sync.ps1` (`-Mode copy -InitAgentsMd`) or `adapters/sync.sh` (`--mode copy --init-agents-md`) targeting the project root.
3. If `AGENTS.md` already exists, prepend the Step 3 bootstrap line without removing existing rules. If newly created, fill in stack, build, test, and lint commands from the project's config files.
4. If another tool-specific root instruction file (such as `CLAUDE.md` or `GEMINI.md`) already exists, prepend `Follow AGENTS.md in this repository root.` without overwriting existing content.
5. Verify `.s-protocol/CORE.md` and `.s-protocol/gates/*.md` exist. Do not edit `.s-protocol/`, change `.gitignore`, or commit unless asked.

## Updating

- **Copy mode:** Re-run Step 2. Your `AGENTS.md` is never overwritten.
- **Link mode:** Run `git pull` inside `s-protocol`.

# agent-core

A tiny, stack-agnostic engineering rulebook for AI coding agents. It keeps always-on rules small (`CORE.md`) and loads quality gates (`plan`, `debug`, `ux`, `review`, `verify`) only when needed.

## Setup

### 1. Get `agent-core`
- **Open machine:** `git clone https://github.com/seanzx9/agent-core.git`
- **Closed / air-gapped workspace:** Copy or unzip `agent-core` into your environment.

### 2. Add it to your project
Run this from inside your `agent-core` folder. **Copy mode is the default**—it works everywhere (open, closed, sandboxed, Docker, and WSL).

**Windows (PowerShell):**
```powershell
.\adapters\sync.ps1 -TargetDir "C:\path\to\your-project" -Mode copy -InitAgentsMd
```

**macOS / Linux / WSL (Bash):**
```bash
./adapters/sync.sh --target "/path/to/your-project" --mode copy --init-agents-md
```

This copies a read-only `.agent-core/` folder into your project and creates a starter `AGENTS.md` if you don't already have one. *(Commit `.agent-core/` to share rules with teammates/containers, or add it to `.gitignore` to keep it local.)*

<details>
<summary>Other options: Live Link (auto-updates) or Manual Copy (no scripts)</summary>

- **Live Link (open local repos only):** Replace `copy` with `link` in Step 2 so `git pull` in `agent-core` updates all linked projects at once. Add `.agent-core/` to your global Git ignore file (`git config --global --get core.excludesfile`) so it stays out of commits. *(If a sandbox or container blocks `.agent-core/`, use `copy` mode.)*
- **Manual Copy (no scripts allowed):** Copy `agent-core/core/` into `<your-project>/.agent-core/`.

</details>

### 3. Wire up your project's `AGENTS.md`
- **Already have an `AGENTS.md`?** Paste this line at the top:
  ```markdown
  Before taking any action, read `.agent-core/CORE.md` (if missing, STOP and tell the user). Never modify `.agent-core/`. Precedence: `User Prompt > This File / Domain Rules > .agent-core/CORE.md`.
  ```
- **Just created `AGENTS.md`?** Open it and fill in your stack, build/test/lint commands, and project-specific rules.
- **Using Claude Code or Gemini CLI?** Create a 1-line `CLAUDE.md` or `GEMINI.md` in your project root:
  ```markdown
  Follow `AGENTS.md` in this repository root.
  ```

---

## Updating

- **Copy mode:** Re-run Step 2. Your `AGENTS.md` is never overwritten.
- **Link mode:** Run `git pull` inside `agent-core`.

## How It Works

- **Precedence:** `User Prompt > Project AGENTS.md > CORE.md`. Put stack and repo rules in `AGENTS.md`; never edit `.agent-core/`.
- **Pipeline:** `Inspect → Pre-Flight → Debug → UX → Plan → Implement → Review → Verify`.
- **Read-only routes (0 edits):** Q&A, Investigation/Debugging (`debug`), Reviews/Audits (`review` + `ux`), and Design/Specs (`ux` + `plan`).
- **Risk tiers:** Only `plan` scales (`Low` skips, `Medium` gives 3–5 bullets, `High` waits for approval; security/destructive work is never `Low`). Other gates always run when triggered.
- **Verify-fix loop:** Auto-retries edit failures (`debug → implement → review → verify`), pivoting after 2 same-error attempts and stopping at 3 same-error attempts, 7 total loops, or any infra blocker. Falls back to a Manual Test Plan when automation isn't available.

## Structure

```text
agent-core/
├── core/
│   ├── CORE.md          # Always-loaded kernel
│   └── gates/           # On-demand gates (plan, debug, ux, review, verify)
└── adapters/
    ├── AGENTS.md.tpl    # Starter project AGENTS.md
    ├── sync.ps1         # Windows deployer
    └── sync.sh          # macOS / Linux / WSL deployer
```

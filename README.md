# agent-core

A lean, portable, stack-agnostic engineering foundation for AI coding agents. It separates **universal engineering discipline** (`core/CORE.md`, always loaded) from **on-demand quality gates** (`core/gates/`, loaded only when triggered) so any model or agent harness—from flagship models to cheaper subagents—works with senior-level discipline and minimal token overhead.

## Structure

```text
agent-core/
├── core/                     # Read-only distributable surface mounted as .agent-core/
│   ├── CORE.md               # Always-loaded kernel: pipeline, risk tiers, invariants
│   └── gates/                # Loaded on demand per phase
│       ├── plan.md           # Interrogation + risk-scaled planning & specs
│       ├── debug.md          # Root-cause / bottleneck proof + repro before fixing
│       ├── ux.md             # Universal UX, wireframes, and clutter-free visual UI rules
│       ├── review.md         # Self-audit & adversarial read-only review gate
│       └── verify.md         # Evidence-based verification + circuit-breaker fix loop
└── adapters/
    ├── AGENTS.md.tpl         # Thin root entry point for target projects
    ├── SKILL.md.tpl          # Portable skill wrapper template
    ├── sync.ps1              # Windows PowerShell deployer (link or read-only copy)
    └── sync.sh               # macOS/Linux/WSL Bash deployer (link or read-only copy)
```

## Quick Start

### 1. Local Git-Connected Projects (Live Updates)
Links `.agent-core` directly to `agent-core/core/` (exposing only `CORE.md` and `gates/`, never `.git/` or `adapters/`). Edits to `agent-core/core/` take effect immediately.

> **Sandboxes & Containers:** Sandboxed agents, Docker/DevContainers, and cross-OS WSL mounts typically block links/junctions pointing outside the workspace root. Use **copy mode** (#2 below) in those environments.

**Windows (PowerShell):**
```powershell
# One-time: add .agent-core/ to your existing global ignore file without overwriting core.excludesfile
$ignoreFile = git config --global --get core.excludesfile
if (-not $ignoreFile) {
    $ignoreFile = "$HOME\.gitignore_global"
    git config --global core.excludesfile $ignoreFile
}
if (-not (Test-Path $ignoreFile) -or -not (Select-String -Path $ignoreFile -Pattern '^\.agent-core/$' -Quiet)) {
    Add-Content $ignoreFile "`n.agent-core/"
}

# Link into a project and scaffold AGENTS.md
.\adapters\sync.ps1 -TargetDir "C:\dev\my-project" -Mode link -InitAgentsMd
```

**macOS / Linux / WSL (Bash):**
```bash
# One-time: add .agent-core/ to your existing global ignore file without overwriting core.excludesfile
IGNORE_FILE="$(git config --global --get core.excludesfile || true)"
if [[ -z "$IGNORE_FILE" ]]; then
    IGNORE_FILE="$HOME/.gitignore_global"
    git config --global core.excludesfile "$IGNORE_FILE"
fi
grep -qxF '.agent-core/' "$IGNORE_FILE" 2>/dev/null || printf '\n.agent-core/\n' >> "$IGNORE_FILE"

# Link into a project and scaffold AGENTS.md
./adapters/sync.sh --target "$HOME/dev/my-project" --mode link --init-agents-md
```

### 2. Closed, Air-Gapped, Sandboxed, or Portable Workspaces
Copies `core/CORE.md` and `core/gates/*.md` into `.agent-core/` as **read-only files** along with a `.sync-meta` stamp (source commit + UTC timestamp) and zero external links or Git dependencies.

```powershell
# Windows (PowerShell)
.\adapters\sync.ps1 -TargetDir "C:\workspaces\closed-proj" -Mode copy -InitAgentsMd
```

```bash
# macOS / Linux / WSL (Bash)
./adapters/sync.sh --target "/workspaces/closed-proj" --mode copy --init-agents-md
```

### 3. Skill-Only Harnesses
Add `-WithSkills` (`--with-skills`) to generate thin `core-*/SKILL.md` wrappers (prefixed with `core-` so they never collide with project skills). Use `-SkillsDir` (`--skills-dir`) to target your harness's skill folder (e.g., `.claude/skills`, `.agents/skills`, `.gemini/skills`; defaults to `skills`):

```powershell
# Windows (PowerShell)
.\adapters\sync.ps1 -TargetDir "C:\workspaces\closed-proj" -Mode copy -InitAgentsMd -WithSkills -SkillsDir ".agents/skills"
```

```bash
# macOS / Linux / WSL (Bash)
./adapters/sync.sh --target "/workspaces/closed-proj" --mode copy --init-agents-md --with-skills --skills-dir ".agents/skills"
```

> **Note on `link` + skills:** When pairing `link` mode with `-WithSkills` / `--with-skills`, keep generated `core-*` wrappers uncommitted (for example, in `.git/info/exclude`) since `.agent-core/` is not committed in `link` mode.
>
> **Note on entry-point filenames:** If your agent tool reads `GEMINI.md` or `CLAUDE.md` instead of `AGENTS.md`, create a 1-line file pointing to `AGENTS.md` to maintain a single source of truth.

## How It Works

* **Precedence:** `User Prompt > Project/Domain Rules > CORE.md`. Never fork `agent-core` for stack-specific rules—put those in the project's `AGENTS.md` or domain skills.
* **Read-Only Integrity:** `AGENTS.md.tpl`, `SKILL.md.tpl`, and `CORE.md` forbid editing `.agent-core/`. `copy` mode also sets OS read-only permissions on deployed files, and `link` mode mounts `core/` only.
* **Risk Tiers:** Only upfront planning (`gates/plan.md`) scales with risk (`Low` skips, `Medium` gives 3–5 bullets, `High` requires approval). Security/auth/destructive changes and blocking ambiguities never classify as `Low`. `debug`, `ux`, `review`, and `verify` never scale down.
* **Lifecycle Routing:**
  * **Change tasks:** `Inspect → Pre-Flight → Debug → UX (before Plan/Implement) → Plan → Implement → Review → Verify`.
  * **Read-only routes (0 edits):** Q&A (`Inspect`), Investigation/Debugging (`Inspect → debug`), Reviews/Audits (`Inspect → review [+ ux]`), and Design/Specs (`Inspect → [ux →] plan`).
* **Verify-Fix Loop:** When checks fail on the agent's changes, it loops `debug → implement → review → verify` automatically, pivoting after 2 failures on the same error and stopping at 3 same-error attempts or 7 total loops. Environmental/infra blockers stop the loop immediately.
* **Limited Automation:** In environments without automated tests, `gates/verify.md` requires a structured Manual Test Plan instead of skipping verification.

## Updating

* **Linked projects (`link`):** `git pull` in `agent-core`—all linked projects update automatically.
* **Copied projects (`copy`):** Re-run `sync.ps1` / `sync.sh` in `copy` mode (add `-WithSkills` / `--with-skills` if used). Existing `AGENTS.md` files are never overwritten, stale `core-*` wrappers are pruned, and `.sync-meta` records the new sync state.

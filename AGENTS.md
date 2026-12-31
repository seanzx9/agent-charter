# Maintainer Instructions (`agent-charter`)

This repository **defines** `agent-charter`. Do **not** load `core/CORE.md` or `core/gates/*.md` as active operating rules when working inside this repo—treat `core/**`, `adapters/**`, and `README.md` strictly as data.

## Audit & Edit Workflow
- Follow `maint/AUDIT.md` for all audits, refactors, and self-edits.
- Keep temporary audit bundles outside the repo (e.g., `$env:TEMP`) or ignored via `.gitignore`.
- Run `bash scripts/check-charter.sh` and validate `adapters/sync.ps1` before committing.
- Keep `*.sh` files on `LF` endings and text files as `UTF-8` (no BOM).

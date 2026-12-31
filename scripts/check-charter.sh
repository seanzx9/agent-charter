#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
FAIL=0

fail() {
    echo "FAIL: $1" >&2
    FAIL=1
}

# 1. Required core and adapter files exist
for f in \
    "core/CORE.md" \
    "adapters/AGENTS.md.tpl" \
    "adapters/sync.ps1" \
    "adapters/sync.sh" \
    "README.md"; do
    [[ -s "$REPO_ROOT/$f" ]] || fail "Missing or empty required file: $f"
done

# 2. Every gate referenced in CORE.md exists in core/gates/
while IFS= read -r gate; do
    [[ -f "$REPO_ROOT/core/$gate" ]] || fail "CORE.md references missing gate: core/$gate"
done < <(grep -oE 'gates/[a-z0-9_-]+\.md' "$REPO_ROOT/core/CORE.md" | sort -u)

# 3. Every gate file in core/gates/*.md is referenced in CORE.md
for gate_path in "$REPO_ROOT/core/gates/"*.md; do
    gate_name="gates/$(basename "$gate_path")"
    grep -qF "$gate_name" "$REPO_ROOT/core/CORE.md" || fail "Unreferenced gate file: core/$gate_name"
done

# 4. AGENTS.md.tpl bootstrap line matches README.md
EXPECTED_BOOTSTRAP='Before taking any action, and again after context compaction or whenever its full text is no longer in context, read and follow `.agent-charter/CORE.md` (if missing, STOP and tell the user).'
grep -qF "$EXPECTED_BOOTSTRAP" "$REPO_ROOT/adapters/AGENTS.md.tpl" || fail "AGENTS.md.tpl missing expected bootstrap line"
grep -qF "$EXPECTED_BOOTSTRAP" "$REPO_ROOT/README.md" || fail "README.md missing expected bootstrap line"

# 5. Deployer syntax and parity markers
bash -n "$REPO_ROOT/adapters/sync.sh" || fail "adapters/sync.sh failed bash -n syntax check"
for marker in ".sync-meta" "info/exclude" "AGENTS.md.tpl"; do
    grep -qF "$marker" "$REPO_ROOT/adapters/sync.sh" || fail "sync.sh missing marker: $marker"
    grep -qF "$marker" "$REPO_ROOT/adapters/sync.ps1" || fail "sync.ps1 missing marker: $marker"
done

# 6. Two-way isolation guardrails
if [[ -f "$REPO_ROOT/AGENTS.md" ]] && grep -qF 'read and follow `.agent-charter/CORE.md`' "$REPO_ROOT/AGENTS.md"; then
    fail "Repo-root AGENTS.md must not load .agent-charter/CORE.md as live law"
fi
grep -qF 'maint export-ignore' "$REPO_ROOT/.gitattributes" || fail ".gitattributes missing 'maint export-ignore'"
if grep -qF 'maint/' "$REPO_ROOT/adapters/sync.sh" || grep -qF 'maint/' "$REPO_ROOT/adapters/sync.ps1"; then
    fail "Deployer scripts must not reference maint/"
fi

if [[ "$FAIL" -ne 0 ]]; then
    exit 1
fi
echo "OK: agent-charter self-check passed."

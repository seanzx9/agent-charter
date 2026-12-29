#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: sync.sh --target <dir> [--mode link|copy] [--init-agents-md]

Options:
  --target <dir>         Target workspace directory (required)
  --mode <link|copy>     Deploy mode: symlink to core/ or read-only copy (default: copy)
  --init-agents-md       Scaffold root AGENTS.md if it does not already exist
  -h, --help             Show this help message
EOF
}

TARGET_DIR=""
MODE="copy"
INIT_AGENTS_MD=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        --target)
            [[ $# -ge 2 ]] || { echo "Error: --target requires a value" >&2; exit 1; }
            TARGET_DIR="$2"
            shift 2
            ;;
        --mode)
            [[ $# -ge 2 ]] || { echo "Error: --mode requires a value" >&2; exit 1; }
            MODE="$2"
            shift 2
            ;;
        --init-agents-md)
            INIT_AGENTS_MD=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Error: Unknown argument: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
done

if [[ -z "$TARGET_DIR" ]]; then
    echo "Error: --target is required" >&2
    usage >&2
    exit 1
fi

if [[ "$MODE" != "link" && "$MODE" != "copy" ]]; then
    echo "Error: --mode must be 'link' or 'copy' (got '$MODE')" >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
CORE_REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd -P)"
CORE_DIST_DIR="$CORE_REPO_ROOT/core"

if [[ ! -f "$CORE_DIST_DIR/CORE.md" ]]; then
    echo "Error: Missing core distribution files at: $CORE_DIST_DIR" >&2
    exit 1
fi

if [[ ! -d "$TARGET_DIR" ]]; then
    echo "Error: Target directory does not exist or is not a directory: $TARGET_DIR" >&2
    exit 1
fi

RESOLVED_TARGET="$(cd "$TARGET_DIR" && pwd -P)"
if [[ "$RESOLVED_TARGET" == "$CORE_REPO_ROOT" || "$RESOLVED_TARGET" == "$CORE_REPO_ROOT/"* ]]; then
    echo "Error: Target directory cannot be inside the agent-core repository: $RESOLVED_TARGET" >&2
    exit 1
fi

DEST_CORE="$RESOLVED_TARGET/.agent-core"

# 1. Clean existing .agent-core (symlink or read-only folder)
if [[ -L "$DEST_CORE" ]]; then
    rm -f "$DEST_CORE"
elif [[ -e "$DEST_CORE" ]]; then
    chmod -R u+w "$DEST_CORE" 2>/dev/null || true
    rm -rf "$DEST_CORE"
fi

# 2. Link (symlink to core/ only) or Copy (read-only vendored snapshot)
if [[ "$MODE" == "link" ]]; then
    ln -s "$CORE_DIST_DIR" "$DEST_CORE"
    echo "Linked $DEST_CORE -> $CORE_DIST_DIR"
    echo "Note: Sandboxed or containerized agents may block symlinks outside the workspace; use --mode copy there."
else
    mkdir -p "$DEST_CORE/gates"
    cp "$CORE_DIST_DIR/CORE.md" "$DEST_CORE/CORE.md"
    cp "$CORE_DIST_DIR/gates/"*.md "$DEST_CORE/gates/"

    COMMIT="unknown"
    if command -v git >/dev/null 2>&1 && [[ -e "$CORE_REPO_ROOT/.git" ]]; then
        REV="$(git -C "$CORE_REPO_ROOT" rev-parse --short HEAD 2>/dev/null || true)"
        if [[ -n "$REV" ]]; then
            COMMIT="$REV"
        fi
    fi

    SYNCED_AT="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    cat > "$DEST_CORE/.sync-meta" <<EOF
mode=copy
source_commit=$COMMIT
synced_at=$SYNCED_AT
EOF

    find "$DEST_CORE" -type f -exec chmod 444 {} +
    echo "Copied core + gates to $DEST_CORE (read-only)"
fi

# 3. Optionally scaffold root AGENTS.md (never overwrites existing)
if [[ "$INIT_AGENTS_MD" -eq 1 ]]; then
    DEST_AGENTS="$RESOLVED_TARGET/AGENTS.md"
    if [[ ! -e "$DEST_AGENTS" ]]; then
        cp "$SCRIPT_DIR/AGENTS.md.tpl" "$DEST_AGENTS"
        echo "Created $DEST_AGENTS"
    else
        echo "Skipped AGENTS.md (already exists)"
    fi
fi

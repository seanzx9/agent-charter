#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: sync.sh --target <dir> [--mode link|copy] [--init-agents-md] [--track]

Options:
  --target <dir>         Target workspace directory (required)
  --mode <link|copy>     Deploy mode: symlink to core/ or read-only copy (default: copy)
  --init-agents-md       Scaffold root AGENTS.md if it does not already exist
  --track                Skip adding .agent-charter/ to .git/info/exclude (copy mode only)
  -h, --help             Show this help message
EOF
}

TARGET_DIR=""
MODE="copy"
INIT_AGENTS_MD=0
TRACK=0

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
        --track)
            TRACK=1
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

if [[ "$TRACK" -eq 1 && "$MODE" == "link" ]]; then
    echo "Error: Cannot use --track with --mode link (links point to a local path outside the repo)." >&2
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
    echo "Error: Target directory cannot be inside the agent-charter repository: $RESOLVED_TARGET" >&2
    exit 1
fi

DEST_CORE="$RESOLVED_TARGET/.agent-charter"

# 1. Clean existing .agent-charter (symlink or read-only folder)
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

# 3. Exclude .agent-charter/ in local .git/info/exclude unless --track is set
if [[ "$TRACK" -eq 0 ]]; then
    EXCLUDE_PATH=""
    if command -v git >/dev/null 2>&1; then
        RAW_EXCLUDE="$(git -C "$RESOLVED_TARGET" rev-parse --git-path info/exclude 2>/dev/null || true)"
        if [[ -n "$RAW_EXCLUDE" ]]; then
            RAW_EXCLUDE="${RAW_EXCLUDE%$'\r'}"
            if [[ "$RAW_EXCLUDE" =~ ^[A-Za-z]:[/\\] ]]; then
                if command -v cygpath >/dev/null 2>&1; then
                    if ! EXCLUDE_PATH="$(cygpath -u "$RAW_EXCLUDE")"; then
                        echo "Error: Failed to normalize exclude path: $RAW_EXCLUDE" >&2
                        exit 1
                    fi
                else
                    EXCLUDE_PATH="$RAW_EXCLUDE"
                fi
            elif [[ "$RAW_EXCLUDE" == /* ]]; then
                EXCLUDE_PATH="$RAW_EXCLUDE"
            else
                EXCLUDE_PATH="$RESOLVED_TARGET/$RAW_EXCLUDE"
            fi
        fi
    elif [[ -d "$RESOLVED_TARGET/.git" ]]; then
        EXCLUDE_PATH="$RESOLVED_TARGET/.git/info/exclude"
    fi

    if [[ -n "$EXCLUDE_PATH" ]]; then
        EXCLUDE_DIR="$(dirname "$EXCLUDE_PATH")"
        if ! mkdir -p "$EXCLUDE_DIR"; then
            echo "Error: Failed to create exclude directory: $EXCLUDE_DIR" >&2
            exit 1
        fi
        if [[ -e "$EXCLUDE_PATH" && ! -f "$EXCLUDE_PATH" ]]; then
            echo "Error: Exclude path is not a regular file: $EXCLUDE_PATH" >&2
            exit 1
        fi
        if [[ ! -f "$EXCLUDE_PATH" ]] || ! grep -qE '^[[:space:]]*/?\.agent-charter/[[:space:]]*$' "$EXCLUDE_PATH"; then
            PREFIX=""
            if [[ -s "$EXCLUDE_PATH" ]] && [[ -n "$(tail -c 1 "$EXCLUDE_PATH")" ]]; then
                PREFIX=$'\n'
            fi
            if ! (printf '%s.agent-charter/\n' "$PREFIX" >> "$EXCLUDE_PATH"); then
                echo "Error: Failed to write exclude file: $EXCLUDE_PATH" >&2
                exit 1
            fi
            echo "Added .agent-charter/ to $EXCLUDE_PATH"
        fi
    fi
fi

# 4. Optionally scaffold root AGENTS.md (never overwrites existing)
if [[ "$INIT_AGENTS_MD" -eq 1 ]]; then
    DEST_AGENTS="$RESOLVED_TARGET/AGENTS.md"
    if [[ ! -e "$DEST_AGENTS" ]]; then
        cp "$SCRIPT_DIR/AGENTS.md.tpl" "$DEST_AGENTS"
        echo "Created $DEST_AGENTS"
    else
        echo "Skipped AGENTS.md (already exists)"
    fi
fi

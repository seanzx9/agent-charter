#!/usr/bin/env bash
set -euo pipefail
shopt -u patsub_replacement 2>/dev/null || true

usage() {
    cat <<'EOF'
Usage: sync.sh --target <dir> [--mode link|copy] [--init-agents-md] [--with-skills] [--skills-dir <rel-path>]

Options:
  --target <dir>         Target workspace directory (required)
  --mode <link|copy>     Deploy mode: symlink to core/ or read-only copy (default: copy)
  --init-agents-md       Scaffold root AGENTS.md if it does not already exist
  --with-skills          Generate thin core-* SKILL.md wrappers
  --skills-dir <path>    Relative skills directory inside target (default: skills)
  -h, --help             Show this help message
EOF
}

TARGET_DIR=""
MODE="copy"
INIT_AGENTS_MD=0
WITH_SKILLS=0
SKILLS_DIR="skills"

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
        --with-skills)
            WITH_SKILLS=1
            shift
            ;;
        --skills-dir)
            [[ $# -ge 2 ]] || { echo "Error: --skills-dir requires a value" >&2; exit 1; }
            SKILLS_DIR="$2"
            shift 2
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

if [[ "$WITH_SKILLS" -eq 1 ]]; then
    if [[ -z "$SKILLS_DIR" || "$SKILLS_DIR" == /* || "$SKILLS_DIR" == ".." || "$SKILLS_DIR" == "../"* || "$SKILLS_DIR" == *"/.." || "$SKILLS_DIR" == *"/../"* ]]; then
        echo "Error: --skills-dir must be a safe relative path inside target: $SKILLS_DIR" >&2
        exit 1
    fi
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

# 4. Optionally generate thin core-* SKILL.md wrappers
if [[ "$WITH_SKILLS" -eq 1 ]]; then
    SKILLS_ROOT="$RESOLVED_TARGET/$SKILLS_DIR"
    TEMPLATE="$(cat "$SCRIPT_DIR/SKILL.md.tpl")"

    SKILL_ENTRIES=(
        "engineering|CORE.md|Use for every engineering task: always-on core rules, risk tiers, and execution pipeline."
        "plan|gates/plan.md|Interrogate ambiguities and produce a risk-scaled plan or design spec before coding."
        "debug|gates/debug.md|Prove root cause or bottleneck with evidence and reproduction before proposing any fix."
        "ux|gates/ux.md|Enforce user-first flows, error recovery, wireframes, and clutter-free UI before editing."
        "review|gates/review.md|Self-audit changes or run adversarial read-only reviews for defects and zero slop."
        "verify|gates/verify.md|Prove changes work via automated checks or a structured Manual Test Plan."
    )

    if [[ -d "$SKILLS_ROOT" ]]; then
        for existing_dir in "$SKILLS_ROOT"/core-*; do
            [[ -d "$existing_dir" ]] || continue
            base_name="$(basename "$existing_dir")"
            keep=0
            for entry in "${SKILL_ENTRIES[@]}"; do
                IFS='|' read -r s_name _ _ <<< "$entry"
                if [[ "$base_name" == "core-$s_name" ]]; then
                    keep=1
                    break
                fi
            done
            if [[ "$keep" -eq 0 ]]; then
                rm -rf "$existing_dir"
            fi
        done
    fi

    for entry in "${SKILL_ENTRIES[@]}"; do
        IFS='|' read -r s_name s_path s_desc <<< "$entry"
        skill_dir="$SKILLS_ROOT/core-$s_name"
        mkdir -p "$skill_dir"
        content="$TEMPLATE"
        content="${content//\{\{NAME\}\}/$s_name}"
        content="${content//\{\{DESCRIPTION\}\}/$s_desc}"
        content="${content//\{\{TARGET_PATH\}\}/$s_path}"
        printf '%s\n' "$content" > "$skill_dir/SKILL.md"
    done

    echo "Generated core-* SKILL.md wrappers in $SKILLS_ROOT"

    if [[ "$MODE" == "link" ]]; then
        echo "Warning: --mode link with --with-skills wrote files under $SKILLS_DIR. Keep them uncommitted (e.g., via .git/info/exclude) because .agent-core/ is not committed in link mode."
    fi
fi

#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT_ROOT="$(dirname "$SCRIPT_DIR")"
TEMPLATES_DIR="$VAULT_ROOT/templates"
SKILLS_DIR="$VAULT_ROOT/skills"
EXTERNAL_REGISTRY="$SCRIPT_DIR/external-skills.txt"

TARGET_PATH=""
PROFILE="core"
INSTALL_EXTERNAL=false
FORCE=false

usage() {
    echo "Usage: $0 --target <path> [--profile core|backend|fullstack|science|research|all] [--install-external] [--force]"
    exit 1
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --target)
            TARGET_PATH="$2"
            shift 2
            ;;
        --profile)
            PROFILE="$2"
            shift 2
            ;;
        --install-external)
            INSTALL_EXTERNAL=true
            shift
            ;;
        --force)
            FORCE=true
            shift
            ;;
        *)
            usage
            ;;
    esac
done

if [[ -z "$TARGET_PATH" ]]; then
    usage
fi

case "$PROFILE" in
    core|backend|fullstack|science|research|all) ;;
    *)
        echo "[ERROR] Invalid profile: $PROFILE"
        exit 1
        ;;
esac

mkdir -p "$TARGET_PATH"
RESOLVED_TARGET="$(cd "$TARGET_PATH" && pwd)"

echo "[agent-vault] Target: $RESOLVED_TARGET | Profile: $PROFILE"

# 1. Copy Root Markdown Templates
for file in AGENTS.md ARCHITECTURE.md CONVENTIONS.md SECURITY.md; do
    if [[ -f "$RESOLVED_TARGET/$file" && "$FORCE" == false ]]; then
        echo "  [SKIP] $file already exists (use --force to overwrite)"
    else
        cp "$TEMPLATES_DIR/$file" "$RESOLVED_TARGET/$file"
        echo "  [OK]   Copied $file"
    fi
done

# 2. Create Multi-Agent Bridges
for bridge in CLAUDE.md GEMINI.md; do
    if [[ ! -f "$RESOLVED_TARGET/$bridge" ]]; then
        printf "@AGENTS.md\n" > "$RESOLVED_TARGET/$bridge"
        echo "  [OK]   Created bridge $bridge -> @AGENTS.md"
    fi
done

# 3. Copy Local Vault Skills Based on Profile
LOCAL_SKILLS=("project-bootstrapper" "strict-scope-guard" "verification-gate")

case "$PROFILE" in
    backend|science)
        LOCAL_SKILLS+=("python-ai-backend")
        ;;
    fullstack|all)
        LOCAL_SKILLS+=("python-ai-backend" "fullstack-web-app")
        ;;
esac

TARGET_SKILLS_ROOT="$RESOLVED_TARGET/.agents/skills"
mkdir -p "$TARGET_SKILLS_ROOT"

for skill in "${LOCAL_SKILLS[@]}"; do
    if [[ -d "$SKILLS_DIR/$skill" ]]; then
        rm -rf "${TARGET_SKILLS_ROOT:?}/$skill"
        cp -R "$SKILLS_DIR/$skill" "$TARGET_SKILLS_ROOT/$skill"
        echo "  [OK]   Installed local skill: $skill"
    fi
done

# 4. Optional External Community Skills Installation
if [[ "$INSTALL_EXTERNAL" == true ]]; then
    if ! command -v npx >/dev/null 2>&1; then
        echo "  [WARN] 'npx' not found in PATH. Skipping external skills installation."
    elif [[ -f "$EXTERNAL_REGISTRY" ]]; then
        echo "[agent-vault] Installing external skills for profile '$PROFILE'..."
        (
            cd "$RESOLVED_TARGET"
            while IFS='|' read -r skill_profile repo ext_skill_name _desc; do
                skill_profile="$(echo "$skill_profile" | xargs)"
                [[ -z "$skill_profile" || "$skill_profile" == \#* ]] && continue
                repo="$(echo "$repo" | xargs)"
                ext_skill_name="$(echo "$ext_skill_name" | xargs)"

                if [[ "$PROFILE" == "all" || "$skill_profile" == "core" || "$skill_profile" == "$PROFILE" ]]; then
                    if [[ "$ext_skill_name" == "*" ]]; then
                        echo "  [RUN]  npx skills add $repo -y"
                        npx skills add "$repo" -y
                    else
                        echo "  [RUN]  npx skills add $repo --skill $ext_skill_name -y"
                        npx skills add "$repo" --skill "$ext_skill_name" -y
                    fi
                fi
            done < "$EXTERNAL_REGISTRY"
        )
    fi
fi

echo ""
echo "[agent-vault] Initialization complete."
echo "Next step: Open the target project in your coding agent and run:"
echo "  'Use the project-bootstrapper skill to scan this repo and populate AGENTS.md and ARCHITECTURE.md.'"

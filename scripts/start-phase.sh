#!/usr/bin/env bash
set -euo pipefail

PHASE="${1:?Usage: ./scripts/start-phase.sh PHASE_NAME [low|medium|high|xhigh]}"
EFFORT="${2:-low}"
MODEL="${CODEX_MODEL:-gpt-5.6-sol}"
PROMPTS_FILE="codex/phase-prompts.md"
BRANCH="codex/${PHASE}"
OUTPUT_FILE="codex-last-message.txt"

case "$EFFORT" in
  low|medium|high|xhigh) ;;
  *) echo "Invalid reasoning effort: $EFFORT" >&2; exit 2 ;;
esac

[[ -f AGENTS.md ]] || { echo "Missing AGENTS.md" >&2; exit 2; }
[[ -f docs/master-specification.md ]] || { echo "Missing docs/master-specification.md" >&2; exit 2; }
[[ -f "$PROMPTS_FILE" ]] || { echo "Missing $PROMPTS_FILE" >&2; exit 2; }
command -v codex >/dev/null 2>&1 || { echo "Codex CLI is not installed." >&2; exit 2; }
[[ -z "$(git status --porcelain)" ]] || { echo "Working tree must be clean." >&2; exit 2; }

PROMPT="$({
  awk -v heading="## ${PHASE}" '
    $0 == heading { found=1; next }
    found && /^## / { exit }
    found { print }
  ' "$PROMPTS_FILE"
} | sed '/^[[:space:]]*$/N;/^\n$/D')"

[[ -n "$PROMPT" ]] || { echo "Unknown phase: $PHASE" >&2; exit 2; }

git switch main
git pull --ff-only
if git show-ref --verify --quiet "refs/heads/$BRANCH"; then
  git branch -D "$BRANCH"
fi
git switch -c "$BRANCH"

codex exec \
  --full-auto \
  -m "$MODEL" \
  -c "model_reasoning_effort=$EFFORT" \
  -o "$OUTPUT_FILE" \
  "$PROMPT"

printf '\nCodex phase complete. Review before finishing:\n'
printf '  git status --short\n'
printf '  git diff --stat\n'
printf '  git diff\n'
printf '  cat %s\n' "$OUTPUT_FILE"

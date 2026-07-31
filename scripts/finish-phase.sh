#!/usr/bin/env bash
set -euo pipefail

PHASE="${1:?Usage: bash scripts/finish-phase.sh PHASE_NAME \"Commit message\"}"
MESSAGE="${2:?Commit message is required}"
BRANCH="codex/${PHASE}"

CURRENT="$(git branch --show-current)"
[[ "$CURRENT" == "$BRANCH" ]] || {
  echo "Expected branch $BRANCH; current branch is $CURRENT" >&2
  exit 2
}
command -v gh >/dev/null 2>&1 || {
  echo "GitHub CLI is required. Install it and run: gh auth login" >&2
  exit 2
}

gh auth status >/dev/null
bash scripts/check.sh
rm -f codex-last-message.txt
git add -A

if git diff --cached --quiet; then
  echo "No changes to commit."
else
  git commit -m "$MESSAGE"
fi

git push -u origin "$BRANCH"

if gh pr view "$BRANCH" >/dev/null 2>&1; then
  echo "A pull request already exists for $BRANCH."
else
  gh pr create \
    --draft \
    --base main \
    --head "$BRANCH" \
    --title "$MESSAGE" \
    --body "Implements phase \`$PHASE\`. Repository checks pass locally."
fi

printf '\nDraft pull request created. Review it, then merge with:\n'
printf '  gh pr ready %s\n' "$BRANCH"
printf '  gh pr merge %s --squash --delete-branch\n' "$BRANCH"
printf '  git switch main && git pull --ff-only\n'

#!/usr/bin/env bash
set -euo pipefail

cd "$HOME/git-training-sandbox/scenario05"

echo "==> Scenario 05 Solution"

echo ""
echo "=== Disaster A: Recover from hard reset ==="
ORIGINAL_HEAD=$(git rev-parse HEAD)

git reset --hard HEAD~3
echo "After disaster (3 commits lost):"
git log --oneline

echo ""
echo "Recovering via reflog..."
git reflog | head -10
git reset --hard "$ORIGINAL_HEAD"
echo "After recovery:"
git log --oneline

echo ""
echo "=== Disaster B: Recover deleted branch ==="
BRANCH_TIP=$(git rev-parse experiment/bad-idea)
git branch -D experiment/bad-idea
echo "Branch deleted. Recovering..."
git switch -c experiment/bad-idea "$BRANCH_TIP"
git log --oneline experiment/bad-idea
git switch main

echo ""
echo "=== Disaster C: Recover detached HEAD commit ==="
git checkout HEAD~2

cat >> src/api.js << 'EOF'

// experimental change
EOF
git add src/api.js
git commit -m "experiment: detached HEAD commit"
DETACHED_HASH=$(git rev-parse HEAD)

git switch main
echo "Detached commit hash: $DETACHED_HASH"
git switch -c rescue/detached-work "$DETACHED_HASH"
echo "Rescued into branch:"
git log --oneline rescue/detached-work
git switch main

echo ""
echo "--- Final state ---"
git log --oneline --graph --all --decorate

echo ""
echo "Solution complete."

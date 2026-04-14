#!/usr/bin/env bash
set -euo pipefail

cd "$HOME/git-training-sandbox/ex06"

echo "==> Module 06 Solution"

PAYMENT_HASH=$(git log --oneline | grep "add payment module" | awk '{print $1}')
echo "Reverting: $PAYMENT_HASH"
git revert --no-edit "$PAYMENT_HASH"

echo ""
echo "--- After revert ---"
git log --oneline

git revert --no-edit HEAD
echo ""
echo "--- After revert-of-revert ---"
git log --oneline

echo ""
echo "--- Soft reset: combine updateUser + deleteUser into one commit ---"
git reset --hard HEAD~2
git reset --soft HEAD~2
git commit -m "feat: add updateUser and deleteUser"
git log --oneline

echo ""
echo "--- Simulating accidental hard reset ---"
RECOVERY_HASH=$(git rev-parse HEAD)
git reset --hard HEAD~2
echo "After hard reset:"
git log --oneline

echo ""
echo "--- Recovering via reflog ---"
git reset --hard "$RECOVERY_HASH"
echo "After recovery:"
git log --oneline

echo ""
echo "--- git restore practice ---"
echo "// debug" >> src/users.js
git add src/users.js
git restore --staged src/users.js
git restore src/users.js
git status

echo ""
echo "--- git clean practice ---"
echo "// generated" > src/build-artifact.js
echo "node_modules/" > .cache
git status

echo "Files that would be removed:"
git clean -nfd

git clean -fd
echo "After git clean:"
git status

echo ""
echo "Solution complete."

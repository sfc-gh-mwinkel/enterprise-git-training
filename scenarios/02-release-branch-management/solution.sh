#!/usr/bin/env bash
set -euo pipefail

cd "$HOME/git-training-sandbox/scenario02"

echo "==> Scenario 02 Solution"

git switch release/1.4.0

echo "--- release/1.4.0 files (should NOT have cache.js) ---"
ls src/

cat > src/api.js << 'EOF'
const VERSION = '1.4.0';
function getVersion() { return VERSION; }
function listUsers() { return []; }

function createUser(name) {
  if (!name || name.trim() === '') throw new Error('Name is required');
  return { id: Date.now(), name };
}

function deleteUser(id) { return { deleted: id }; }

module.exports = { getVersion, listUsers, createUser, deleteUser };
EOF
git add src/api.js
git commit -m "fix: require non-empty name in createUser; bump to 1.4.0"

git switch main
git merge --no-ff release/1.4.0 -m "chore: release v1.4.0"
git tag -a v1.4.0 -m "Release 1.4.0"

git switch develop
git merge --no-ff release/1.4.0 -m "chore: merge release/1.4.0 back to develop"
git branch -d release/1.4.0

echo ""
echo "--- main (should NOT have cache.js) ---"
git show main:src 2>/dev/null || ls src/

echo ""
echo "--- develop still has cache.js? ---"
git show develop:src/cache.js 2>/dev/null && echo "YES - cache.js present" || echo "NO"

echo ""
echo "--- Tags ---"
git tag -l

echo ""
echo "--- Graph ---"
git log --oneline --graph --all --decorate

echo ""
echo "Solution complete."

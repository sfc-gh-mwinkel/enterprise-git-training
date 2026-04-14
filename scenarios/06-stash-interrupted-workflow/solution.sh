#!/usr/bin/env bash
set -euo pipefail

cd "$HOME/git-training-sandbox/scenario06"

echo "==> Scenario 06 Solution: Stash — Interrupted Workflow"

echo ""
echo "--- Stash the WIP search work ---"
git stash push -m "WIP: searchUsers implementation"

echo ""
echo "Stash list:"
git stash list

echo ""
echo "Working tree is now clean:"
git status

echo ""
echo "--- Switch to main and apply the hotfix ---"
git switch main

cat > src/auth.js << 'EOF'
function login(user, pass) {
  if (!user || !pass) return false;
  return user === 'admin' && pass === 'secret';
}

module.exports = { login };
EOF

git add src/auth.js
git commit -m "fix: reject empty credentials in login"

echo ""
echo "Hotfix committed on main:"
git log --oneline -3

echo ""
echo "--- Return to feature branch and restore WIP ---"
git switch feature/search
git stash pop

echo ""
echo "WIP restored — api.js has searchUsers again:"
git diff HEAD src/api.js

echo ""
echo "--- Finish the feature and commit ---"
git add src/api.js
git commit -m "feat: add searchUsers to API"

echo ""
echo "--- Stash with a worktree-style workflow: stash branch ---"
echo "// alt search" >> src/api.js
git stash push -m "experimental: try alternate search impl"

echo "Creating a branch directly from the stash:"
git stash branch feature/search-alt stash@{0}
git restore .

echo ""
git log --oneline --graph --all --decorate

echo ""
echo "--- Final state ---"
git switch main

echo ""
echo "Branches:"
git branch -a

echo ""
echo "auth.js on main (has the fix):"
node -e "const {login}=require('./src/auth'); console.log('empty pass:', login('admin','')); console.log('valid:', login('admin','secret'));" 2>/dev/null || cat src/auth.js

echo ""
echo "Solution complete."

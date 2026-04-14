#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="$HOME/git-training-sandbox/sandbox-workspace"
cd "$WORKSPACE"

echo "==> Module 02 Solution"

git switch main
git switch -c feature/user-profile

cat > src/user.js << 'EOF'
function createUser(name, email) {
  return { id: Date.now(), name, email, createdAt: new Date() };
}
module.exports = { createUser };
EOF
git add src/user.js
git commit -m "feat: add user model"

mkdir -p tests
cat > tests/user.test.js << 'EOF'
const { createUser } = require('../src/user');
const u = createUser('Alice', 'alice@example.com');
console.assert(u.name === 'Alice', 'user has correct name');
console.assert(u.email === 'alice@example.com', 'user has correct email');
console.log('User tests passed.');
EOF
git add tests/user.test.js
git commit -m "test: add user model tests"

git push -u origin feature/user-profile

echo ""
echo "--- Tracking status ---"
git branch -vv

git switch main
git merge --no-ff feature/user-profile -m "feat: merge user-profile feature"
git push origin main
git branch -d feature/user-profile
git push origin --delete feature/user-profile
git fetch --prune

echo ""
echo "--- Final branch list ---"
git branch -a

echo ""
echo "--- Final graph ---"
git log --oneline --graph --all --decorate -8

echo ""
echo "Solution complete."

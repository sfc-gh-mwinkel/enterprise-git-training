#!/usr/bin/env bash
set -euo pipefail

SCENARIO="$HOME/git-training-sandbox/scenario02"

echo "==> Setting up Scenario 02: Release Branch Management"
rm -rf "$SCENARIO"
mkdir -p "$SCENARIO/src"
cd "$SCENARIO"
git init -b main
git config user.name "Git Trainee"
git config user.email "trainee@example.com"

cat > src/api.js << 'EOF'
const VERSION = '1.3.0';
function getVersion() { return VERSION; }
function listUsers() { return []; }
module.exports = { getVersion, listUsers };
EOF
git add .
git commit -m "chore: v1.3.0 codebase"
git tag -a v1.3.0 -m "Release 1.3.0"

git switch -c develop

cat >> src/api.js << 'EOF'

function createUser(name) { return { id: Date.now(), name }; }
module.exports = { getVersion, listUsers, createUser };
EOF
git add src/api.js
git commit -m "feat: add createUser endpoint"

cat >> src/api.js << 'EOF'

function deleteUser(id) { return { deleted: id }; }
module.exports = { getVersion, listUsers, createUser, deleteUser };
EOF
git add src/api.js
git commit -m "feat: add deleteUser endpoint"

cat > src/audit.js << 'EOF'
function logAction(action, userId) {
  return { action, userId, timestamp: new Date() };
}
module.exports = { logAction };
EOF
git add src/audit.js
git commit -m "feat: add audit logging"

cat > src/cache.js << 'EOF'
const store = {};
function get(key) { return store[key]; }
function set(key, val) { store[key] = val; }
module.exports = { get, set };
EOF
git add src/cache.js
git commit -m "feat: add cache module (still experimental)"

git switch -c release/1.4.0 HEAD~1
git switch develop

echo ""
echo "==> State:"
git log --oneline --graph --all --decorate
echo ""
echo "develop has 4 new features."
echo "release/1.4.0 was cut BEFORE the experimental cache module."
echo ""
echo "TASK: Prepare the release/1.4.0 branch:"
echo "  - The 'feat: add createUser', 'deleteUser', and 'audit logging' commits are approved"
echo "  - The 'cache module' commit should NOT go to production (too experimental)"
echo "  - Merge to main, tag v1.4.0, merge back to develop"
echo ""
echo "cd $SCENARIO"

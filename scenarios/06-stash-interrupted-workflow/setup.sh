#!/usr/bin/env bash
set -euo pipefail

SCENARIO="$HOME/git-training-sandbox/scenario06"

echo "==> Setting up Scenario 06: Stash — Interrupted Workflow"
rm -rf "$SCENARIO"
mkdir -p "$SCENARIO/src"
cd "$SCENARIO"
git init -b main
git config user.name "Git Trainee"
git config user.email "trainee@example.com"

cat > src/api.js << 'EOF'
function getUser(id) {
  return { id, name: 'Alice' };
}

function listUsers() {
  return [{ id: 1, name: 'Alice' }];
}

module.exports = { getUser, listUsers };
EOF

cat > src/auth.js << 'EOF'
function login(user, pass) {
  return user === 'admin' && pass === 'secret';
}

module.exports = { login };
EOF

git add .
git commit -m "feat: initial API and auth modules"

cat > src/cache.js << 'EOF'
const store = {};
function get(key) { return store[key]; }
function set(key, val) { store[key] = val; }
module.exports = { get, set };
EOF

git add src/cache.js
git commit -m "feat: add cache module"

git switch -c feature/search
cat >> src/api.js << 'EOF'

function searchUsers(query) {
  return [{ id: 1, name: 'Alice' }].filter(u =>
    u.name.toLowerCase().includes(query.toLowerCase())
  );
}
EOF

echo ""
echo "==> State:"
git log --oneline --graph --all --decorate
echo ""
echo "You are mid-way through feature/search."
echo "src/api.js has been modified but NOT committed."
echo ""
git status
echo ""
echo "INTERRUPT: A bug was just reported on main — login() doesn't handle"
echo "empty passwords. You need to fix it NOW without losing your WIP."
echo ""
echo "cd $SCENARIO"

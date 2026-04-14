#!/usr/bin/env bash
set -euo pipefail

EXERCISE="$HOME/git-training-sandbox/ex05"

echo "==> Setting up Module 05 exercise at $EXERCISE"
rm -rf "$EXERCISE"
mkdir -p "$EXERCISE/src"
cd "$EXERCISE"
git init -b main
git config user.name "Git Trainee"
git config user.email "trainee@example.com"

cat > src/auth.js << 'EOF'
function login(user, pass) {
  return user === 'admin' && pass === 'secret';
}
module.exports = { login };
EOF
git add .
git commit -m "feat: add basic auth"

cat > src/api.js << 'EOF'
function getUser(id) { return { id, name: 'User ' + id }; }
module.exports = { getUser };
EOF
git add src/api.js
git commit -m "feat: add API module"

sed -i.bak '/^module\.exports/d' src/auth.js && rm -f src/auth.js.bak
cat >> src/auth.js << 'EOF'

function validateToken(token) {
  if (!token || typeof token !== 'string') return false;
  return token.startsWith('Bearer ') && token.length > 10;
}
module.exports = { login, validateToken };
EOF
git add src/auth.js
git commit -m "fix: add token validation to auth"

sed -i.bak '/^module\.exports/d' src/api.js && rm -f src/api.js.bak
cat >> src/api.js << 'EOF'

function deleteUser(id) { return { deleted: id }; }

module.exports = { getUser, deleteUser };
EOF
git add src/api.js
git commit -m "feat: add delete user endpoint"

cat > src/auth.js << 'EOF'
function login(user, pass) {
  if (!user || !pass) return false;
  return user === 'admin' && pass === 'secret';
}

function validateToken(token) {
  if (!token || typeof token !== 'string') return false;
  return token.startsWith('Bearer ') && token.length > 10;
}

function refreshToken(token) {
  if (!validateToken(token)) throw new Error('Invalid token');
  return 'Bearer refreshed_' + Date.now();
}

module.exports = { login, validateToken, refreshToken };
EOF
git add src/auth.js
git commit -m "feat: add token refresh to auth"

git switch -c release/1.x HEAD~3

cat >> src/auth.js << 'EOF'

function logout(token) {
  return { success: true, token: null };
}
module.exports = { login, logout };
EOF
git add src/auth.js
git commit -m "feat: add logout to release branch"

git switch main

echo ""
echo "==> Branch state:"
git log --oneline --graph --all --decorate
echo ""
echo "main has: fix: add token validation to auth (the important security fix)"
echo "release/1.x branched BEFORE that fix and needs it backported."
echo ""

FIX_HASH=$(git log --oneline --all | grep "fix: add token validation" | awk '{print $1}')
echo "The fix commit hash is: $FIX_HASH"
echo ""
echo "cd $EXERCISE"
echo "then: git log --oneline --graph --all --decorate"

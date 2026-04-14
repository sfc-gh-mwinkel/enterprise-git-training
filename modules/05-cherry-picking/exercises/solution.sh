#!/usr/bin/env bash
set -euo pipefail

cd "$HOME/git-training-sandbox/ex05"

echo "==> Module 05 Solution"

git switch release/1.x

FIX_HASH=$(git log --oneline main | grep "fix: add token validation" | awk '{print $1}')
echo "Cherry picking: $FIX_HASH"
git cherry-pick -x "$FIX_HASH" || true

if grep -q "<<<<<<" src/auth.js 2>/dev/null; then
  cat > src/auth.js << 'EOF'
function login(user, pass) {
  return user === 'admin' && pass === 'secret';
}

function validateToken(token) {
  if (!token || typeof token !== 'string') return false;
  return token.startsWith('Bearer ') && token.length > 10;
}

function logout(token) {
  return { success: true, token: null };
}

module.exports = { login, validateToken, logout };
EOF
  git add src/auth.js
  git cherry-pick --continue --no-edit
fi

echo ""
echo "--- After cherry pick ---"
git log --oneline
git show HEAD --stat

REFRESH_HASH=$(git log --oneline main | grep "feat: add token refresh" | awk '{print $1}')
echo ""
echo "Cherry picking refresh (will conflict): $REFRESH_HASH"

git cherry-pick -x "$REFRESH_HASH" || true

cat > src/auth.js << 'EOF'
function login(user, pass) {
  if (!user || !pass) return false;
  return user === 'admin' && pass === 'secret';
}

function validateToken(token) {
  if (!token || typeof token !== 'string') return false;
  return token.startsWith('Bearer ') && token.length > 10;
}

function logout(token) {
  return { success: true, token: null };
}

function refreshToken(token) {
  if (!validateToken(token)) throw new Error('Invalid token');
  return 'Bearer refreshed_' + Date.now();
}

module.exports = { login, validateToken, logout, refreshToken };
EOF

git add src/auth.js
git cherry-pick --continue --no-edit

echo ""
echo "--- Final state ---"
git log --oneline --graph --all --decorate
echo ""
cat src/auth.js
echo ""
echo "Solution complete."

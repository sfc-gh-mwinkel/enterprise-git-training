#!/usr/bin/env bash
set -euo pipefail

cd "$HOME/git-training-sandbox/scenario04"

echo "==> Scenario 04 Solution"

SECURITY_HASH=$(git log --oneline main | grep "SECURITY" | awk '{print $1}')
echo "Security fix hash: $SECURITY_HASH"

echo ""
echo "--- Backporting to release/1.0 ---"
git switch release/1.0
git cherry-pick -x "$SECURITY_HASH" || true

if [ -f src/crypto.js ] && grep -q "<<<<<<" src/crypto.js 2>/dev/null; then
  cat > src/crypto.js << 'EOF'
function hash(data) {
  if (!data) throw new Error('data is required');
  return Buffer.from(String(data)).toString('base64');
}

module.exports = { hash };
EOF
  git add src/crypto.js
  git cherry-pick --continue --no-edit
fi

git tag -a v1.0.1 -m "Security patch 1.0.1"
echo "release/1.0 content:"
cat src/crypto.js

echo ""
echo "--- Backporting to release/2.0 (may have conflict) ---"
git switch release/2.0
git cherry-pick -x "$SECURITY_HASH" || true

if [ -f src/crypto.js ] && grep -q "<<<<<<" src/crypto.js 2>/dev/null; then
  cat > src/crypto.js << 'EOF'
function hash(data) {
  if (!data) throw new Error('data is required');
  return Buffer.from(String(data)).toString('base64');
}

function encrypt(data, key) {
  if (!key) throw new Error('key is required');
  return data + '_encrypted_' + key;
}

function decrypt(data, key) {
  return data.replace('_encrypted_' + key, '');
}

module.exports = { hash, encrypt, decrypt };
EOF
  git add src/crypto.js
  git cherry-pick --continue --no-edit
fi

git tag -a v2.0.1 -m "Security patch 2.0.1"

echo ""
echo "--- Final graph ---"
git log --oneline --graph --all --decorate

echo ""
echo "--- Tags ---"
git tag -l

echo ""
echo "--- Verify no sign() on release branches ---"
git switch release/1.0
echo "release/1.0 exports:"
node -e "const m = require('./src/crypto'); console.log(Object.keys(m));" 2>/dev/null || echo "(can't run node, check manually)"
git switch release/2.0
echo "release/2.0 exports:"
node -e "const m = require('./src/crypto'); console.log(Object.keys(m));" 2>/dev/null || echo "(can't run node, check manually)"

echo ""
echo "Solution complete."

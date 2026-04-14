#!/usr/bin/env bash
set -euo pipefail

SCENARIO="$HOME/git-training-sandbox/scenario04"

echo "==> Setting up Scenario 04: Backport Cherry Pick"
rm -rf "$SCENARIO"
mkdir -p "$SCENARIO/src"
cd "$SCENARIO"
git init -b main
git config user.name "Git Trainee"
git config user.email "trainee@example.com"

cat > src/crypto.js << 'EOF'
function hash(data) { return Buffer.from(data).toString('base64'); }
module.exports = { hash };
EOF
git add .
git commit -m "feat: add crypto module"
git tag -a v1.0.0 -m "Release 1.0.0"

git switch -c release/1.0
git switch -c release/2.0 main

cat >> src/crypto.js << 'EOF'

function encrypt(data, key) { return data + '_encrypted_' + key; }
module.exports = { hash, encrypt };
EOF
git add src/crypto.js
git commit -m "feat: add encryption"
git tag -a v2.0.0 -m "Release 2.0.0"

git switch main

cat >> src/crypto.js << 'EOF'

function decrypt(data, key) { return data.replace('_encrypted_' + key, ''); }
module.exports = { hash, encrypt, decrypt };
EOF
git add src/crypto.js
git commit -m "feat: add decryption"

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
git commit -m "fix: add input validation to crypto functions (SECURITY)"

cat >> src/crypto.js << 'EOF'

function sign(data, secret) { return hash(data + secret); }
module.exports = { hash, encrypt, decrypt, sign };
EOF
git add src/crypto.js
git commit -m "feat: add signing function"

echo ""
echo "==> State:"
git log --oneline --graph --all --decorate
echo ""
SECURITY_HASH=$(git log --oneline main | grep "SECURITY" | awk '{print $1}')
echo "Security fix commit: $SECURITY_HASH"
echo ""
echo "The 'fix: add input validation (SECURITY)' commit MUST be applied to:"
echo "  - release/1.0 (running v1.0.0)"
echo "  - release/2.0 (running v2.0.0)"
echo ""
echo "The 'feat: add signing function' should NOT be backported."
echo ""
echo "cd $SCENARIO"

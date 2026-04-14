#!/usr/bin/env bash
set -euo pipefail

SCENARIO="$HOME/git-training-sandbox/scenario01"

echo "==> Setting up Scenario 01: Hotfix in Production"
rm -rf "$SCENARIO"
mkdir -p "$SCENARIO/src"
cd "$SCENARIO"
git init -b main
git config user.name "Git Trainee"
git config user.email "trainee@example.com"

cat > src/payment.js << 'EOF'
function processPayment(amount, currency) {
  if (!currency) currency = 'USD';
  return { success: true, amount, currency };
}
module.exports = { processPayment };
EOF

cat > src/auth.js << 'EOF'
function authenticate(apiKey) {
  return apiKey && apiKey.length > 10;
}
module.exports = { authenticate };
EOF

git add .
git commit -m "feat: initial payment and auth modules"
git tag -a v2.0.0 -m "Release 2.0.0"

git switch -c develop

cat > src/notifications.js << 'EOF'
function notify(user, message) {
  console.log(`[NOTIFY] ${user}: ${message}`);
}
module.exports = { notify };
EOF
git add src/notifications.js
git commit -m "feat: add notification module (WIP on develop)"

cat >> src/auth.js << 'EOF'

function refreshToken(token) {
  return `refreshed_${token}_${Date.now()}`;
}
module.exports = { authenticate, refreshToken };
EOF
git add src/auth.js
git commit -m "feat: add token refresh (in progress on develop)"

git switch main

echo ""
echo "==> State:"
git log --oneline --graph --all --decorate
echo ""
echo "Production is at v2.0.0 on main."
echo "develop has 2 in-progress features NOT ready for production."
echo ""
echo "INCIDENT: processPayment() crashes when 'amount' is 0."
echo "Fix needed IMMEDIATELY on v2.0.0 WITHOUT bringing in develop's WIP."
echo ""
echo "cd $SCENARIO"

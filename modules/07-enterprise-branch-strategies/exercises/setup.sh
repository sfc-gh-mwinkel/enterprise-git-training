#!/usr/bin/env bash
set -euo pipefail

EXERCISE="$HOME/git-training-sandbox/ex07"

echo "==> Setting up Module 07 exercise (GitFlow simulation) at $EXERCISE"
rm -rf "$EXERCISE"
mkdir -p "$EXERCISE/src"
cd "$EXERCISE"
git init -b main
git config user.name "Git Trainee"
git config user.email "trainee@example.com"

cat > src/app.js << 'EOF'
const VERSION = '0.1.0';
function start() { return `App v${VERSION} starting`; }
module.exports = { start, VERSION };
EOF
git add .
git commit -m "chore: initial scaffold"
git tag -a v0.1.0 -m "Initial release"

git switch -c develop

cat > src/auth.js << 'EOF'
function login(u, p) { return u === 'admin' && p === 'secret'; }
module.exports = { login };
EOF
git add src/auth.js
git commit -m "feat: add auth module on develop"

git switch -c feature/payment-module develop

cat > src/payment.js << 'EOF'
function charge(amount) { return { success: true, amount }; }
module.exports = { charge };
EOF
git add src/payment.js
git commit -m "feat: add payment module"

cat >> src/payment.js << 'EOF'

function refund(transactionId) { return { refunded: transactionId }; }
module.exports = { charge, refund };
EOF
git add src/payment.js
git commit -m "feat: add refund to payment"

git switch develop
git merge --no-ff feature/payment-module -m "feat: merge payment module"
git branch -d feature/payment-module

echo ""
echo "==> State after feature merge to develop:"
git log --oneline --graph --all --decorate
echo ""
echo "Your tasks:"
echo "  1. Cut a release/1.0.0 branch from develop"
echo "  2. Bump version, update CHANGELOG"
echo "  3. Merge to main, tag v1.0.0"
echo "  4. Merge back to develop"
echo "  5. Simulate a hotfix on main -> hotfix/1.0.1"
echo ""
echo "cd $EXERCISE"

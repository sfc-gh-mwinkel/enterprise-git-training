#!/usr/bin/env bash
set -euo pipefail

cd "$HOME/git-training-sandbox/scenario01"

echo "==> Scenario 01 Solution"

git switch -c hotfix/2.0.1 v2.0.0

cat > src/payment.js << 'EOF'
function processPayment(amount, currency) {
  if (amount === null || amount === undefined || amount < 0) {
    throw new Error('Invalid payment amount');
  }
  if (!currency) currency = 'USD';
  return { success: true, amount, currency };
}
module.exports = { processPayment };
EOF
git add src/payment.js
git commit -m "fix: validate payment amount (guard against null/negative)"

git switch main
git merge --no-ff hotfix/2.0.1 -m "chore: hotfix v2.0.1"
git tag -a v2.0.1 -m "Hotfix release 2.0.1"

git switch develop
git merge --no-ff hotfix/2.0.1 -m "chore: merge hotfix/2.0.1 to develop"

git branch -d hotfix/2.0.1

echo ""
echo "--- Final state ---"
git log --oneline --graph --all --decorate
echo ""
echo "--- Tags ---"
git tag -l
echo ""
echo "--- develop has notification module? ---"
ls src/
echo ""
echo "Solution complete."

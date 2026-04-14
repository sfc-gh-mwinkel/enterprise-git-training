#!/usr/bin/env bash
set -euo pipefail

cd "$HOME/git-training-sandbox/ex07"

echo "==> Module 07 Solution (GitFlow simulation)"

git switch develop
git switch -c release/1.0.0

sed -i.bak "s/0\.1\.0/1.0.0/g" src/app.js && rm -f src/app.js.bak
git add src/app.js
git commit -m "chore: bump version to 1.0.0"

TODAY=$(date +%Y-%m-%d)
cat > CHANGELOG.md << EOF
# Changelog

## [1.0.0] - $TODAY

### Added
- User authentication module
- Payment processing module (charge and refund)
EOF
git add CHANGELOG.md
git commit -m "docs: add CHANGELOG for 1.0.0"

git switch main
git merge --no-ff release/1.0.0 -m "chore: release v1.0.0"
git tag -a v1.0.0 -m "Release version 1.0.0"

git switch develop
git merge --no-ff release/1.0.0 -m "chore: merge release/1.0.0 back to develop"
git branch -d release/1.0.0

git switch main
git switch -c hotfix/1.0.1

cat > src/payment.js << 'EOF'
function charge(amount) {
  if (!amount || amount <= 0) throw new Error('Invalid amount');
  return { success: true, amount };
}

function refund(transactionId) { return { refunded: transactionId }; }

module.exports = { charge, refund };
EOF
git add src/payment.js
git commit -m "fix: validate charge amount in payment module"

sed -i.bak "s/1\.0\.0/1.0.1/g" src/app.js && rm -f src/app.js.bak
git add src/app.js
git commit -m "chore: bump version to 1.0.1"

git switch main
git merge --no-ff hotfix/1.0.1 -m "chore: hotfix v1.0.1"
git tag -a v1.0.1 -m "Hotfix release 1.0.1"

git switch develop
git merge --no-ff hotfix/1.0.1 -m "chore: merge hotfix/1.0.1 to develop"
git branch -d hotfix/1.0.1

echo ""
echo "--- Final GitFlow history ---"
git log --oneline --graph --all --decorate

echo ""
echo "--- Tags ---"
git tag -l

echo ""
echo "--- Remaining branches ---"
git branch

echo ""
echo "Solution complete."

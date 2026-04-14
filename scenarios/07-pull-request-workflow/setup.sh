#!/usr/bin/env bash
set -euo pipefail

SCENARIO="$HOME/git-training-sandbox/scenario07"
ORIGIN="$HOME/git-training-sandbox/scenario07-origin.git"
REVIEWER="$HOME/git-training-sandbox/scenario07-reviewer"

echo "==> Setting up Scenario 07: Pull Request Workflow"
rm -rf "$SCENARIO" "$ORIGIN" "$REVIEWER"

echo "--> Creating shared remote (bare repo)"
git init --bare "$ORIGIN" -b main

echo "--> Setting up author's clone"
mkdir -p "$SCENARIO/src"
cd "$SCENARIO"
git init -b main
git config user.name "Author"
git config user.email "author@example.com"
git remote add origin "$ORIGIN"

cat > src/orders.js << 'EOF'
function createOrder(item, qty) {
  return { id: Date.now(), item, qty, status: 'pending' };
}

function cancelOrder(order) {
  return { ...order, status: 'cancelled' };
}

module.exports = { createOrder, cancelOrder };
EOF

cat > src/inventory.js << 'EOF'
const stock = { widget: 100, gadget: 50 };

function checkStock(item) {
  return stock[item] || 0;
}

module.exports = { checkStock };
EOF

git add .
git commit -m "feat: add orders and inventory modules"
git push -u origin main

echo "--> Setting up reviewer's clone"
git clone "$ORIGIN" "$REVIEWER" --quiet
git -C "$REVIEWER" config user.name "Reviewer"
git -C "$REVIEWER" config user.email "reviewer@example.com"

echo ""
echo "==> State:"
echo "  Origin (bare):  $ORIGIN"
echo "  Author clone:   $SCENARIO"
echo "  Reviewer clone: $REVIEWER"
echo ""
git log --oneline --graph --all --decorate
echo ""
echo "TASK: Implement a validateOrder() function on a feature branch,"
echo "submit it for review, apply feedback, and merge via the PR workflow."
echo ""
echo "cd $SCENARIO"

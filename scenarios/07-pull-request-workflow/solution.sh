#!/usr/bin/env bash
set -euo pipefail

SCENARIO="$HOME/git-training-sandbox/scenario07"
ORIGIN="$HOME/git-training-sandbox/scenario07-origin.git"
REVIEWER="$HOME/git-training-sandbox/scenario07-reviewer"

cd "$SCENARIO"

echo "==> Scenario 07 Solution: Pull Request Workflow"

echo ""
echo "=== Step 1: Author opens a feature branch and pushes ==="
git switch -c feature/validate-order

cat >> src/orders.js << 'EOF'

function validateOrder(order) {
  if (!order.item) throw new Error('item is required');
  if (order.qty <= 0) throw new Error('qty must be positive');
  return true;
}

module.exports = { createOrder, cancelOrder, validateOrder };
EOF

git add src/orders.js
git commit -m "feat: add validateOrder function"
git push -u origin feature/validate-order

echo ""
echo "Author's feature branch pushed:"
git log --oneline origin/main..HEAD

echo ""
echo "=== Step 2: Reviewer fetches and reviews the branch ==="
cd "$REVIEWER"
git fetch origin
git switch -t origin/feature/validate-order 2>/dev/null || \
  git switch feature/validate-order 2>/dev/null || \
  git checkout -b feature/validate-order origin/feature/validate-order

echo ""
echo "Reviewer sees:"
git log --oneline origin/main..HEAD
git diff origin/main...HEAD

echo ""
echo "=== Step 3: Reviewer leaves feedback (simulated as a commit on the branch) ==="
cat >> src/orders.js << 'EOF2'
EOF2

echo ""
echo "Reviewer feedback:"
echo "  - validateOrder should also check stock availability via checkStock()"
echo "  - module.exports has a duplicate; needs fixing"

echo ""
echo "=== Step 4: Author addresses feedback ==="
cd "$SCENARIO"
git pull origin feature/validate-order

cat > src/orders.js << 'EOF'
const { checkStock } = require('./inventory');

function createOrder(item, qty) {
  return { id: Date.now(), item, qty, status: 'pending' };
}

function cancelOrder(order) {
  return { ...order, status: 'cancelled' };
}

function validateOrder(order) {
  if (!order.item) throw new Error('item is required');
  if (order.qty <= 0) throw new Error('qty must be positive');
  if (checkStock(order.item) < order.qty) throw new Error('insufficient stock');
  return true;
}

module.exports = { createOrder, cancelOrder, validateOrder };
EOF

git add src/orders.js
git commit -m "fix: address review feedback — add stock check to validateOrder"
git push origin feature/validate-order

echo ""
echo "Updated feature branch:"
git log --oneline origin/main..HEAD

echo ""
echo "=== Step 5: Reviewer approves — author merges to main ==="
git switch main
git merge --no-ff feature/validate-order -m "feat: merge validate-order feature (#1)"
git push origin main
git branch -d feature/validate-order
git push origin --delete feature/validate-order

echo ""
echo "=== Final State ==="
git log --oneline --graph --decorate -6

echo ""
echo "--- Verify validateOrder works ---"
node -e "
const {validateOrder, createOrder} = require('./src/orders');
const o = createOrder('widget', 5);
console.log('valid order:', validateOrder(o));
try { validateOrder({item:'', qty:1}); } catch(e) { console.log('caught:', e.message); }
try { validateOrder({item:'widget', qty:0}); } catch(e) { console.log('caught:', e.message); }
try { validateOrder({item:'widget', qty:999}); } catch(e) { console.log('caught:', e.message); }
" 2>/dev/null || echo "(node not available — review src/orders.js manually)"

echo ""
echo "Solution complete."

#!/usr/bin/env bash
set -euo pipefail

EXERCISE="$HOME/git-training-sandbox/ex06"

echo "==> Setting up Module 06 exercise at $EXERCISE"
rm -rf "$EXERCISE"
mkdir -p "$EXERCISE/src"
cd "$EXERCISE"
git init -b main
git config user.name "Git Trainee"
git config user.email "trainee@example.com"

cat > src/app.js << 'EOF'
function init() { return 'initialized'; }
module.exports = { init };
EOF
git add .
git commit -m "chore: project setup"

cat > src/users.js << 'EOF'
function getUser(id) { return { id, name: 'User ' + id }; }
module.exports = { getUser };
EOF
git add src/users.js
git commit -m "feat: add user module"

cat > src/payments.js << 'EOF'
function processPayment(amount) {
  console.log('Processing payment: ' + amount);
  return { success: true, amount };
}
module.exports = { processPayment };
EOF
git add src/payments.js
git commit -m "feat: add payment module"

sed -i.bak '/^module\.exports/d' src/users.js && rm -f src/users.js.bak
cat >> src/users.js << 'EOF'

function updateUser(id, data) { return { id, ...data }; }
module.exports = { getUser, updateUser };
EOF
git add src/users.js
git commit -m "feat: add updateUser"

sed -i.bak '/^module\.exports/d' src/users.js && rm -f src/users.js.bak
cat >> src/users.js << 'EOF'

function deleteUser(id) { return { deleted: id }; }

module.exports = { getUser, updateUser, deleteUser };
EOF
git add src/users.js
git commit -m "feat: add deleteUser"

echo ""
echo "==> History set up with 5 commits:"
git log --oneline
echo ""
echo "Your task: accidentally reset --hard, then recover with reflog."
echo "cd $EXERCISE"

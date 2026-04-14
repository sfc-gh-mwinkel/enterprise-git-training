#!/usr/bin/env bash
set -euo pipefail

SANDBOX="$HOME/git-training-sandbox"
ORIGIN="$SANDBOX/sandbox-origin.git"
EXERCISE="$SANDBOX/ex03"

echo "==> Setting up Module 03 exercise at $EXERCISE"

rm -rf "$EXERCISE"
mkdir -p "$EXERCISE"
cd "$EXERCISE"
git init -b main
git config user.name "Git Trainee"
git config user.email "trainee@example.com"

mkdir -p src tests

cat > src/config.js << 'EOF'
const config = {
  port: 3000,
  host: 'localhost',
};
module.exports = { config };
EOF

cat > src/utils.js << 'EOF'
function formatDate(date) {
  return date.toISOString().split('T')[0];
}
module.exports = { formatDate };
EOF

git add .
git commit -m "chore: initial project"

cat >> src/utils.js << 'EOF'

function capitalize(str) {
  return str.charAt(0).toUpperCase() + str.slice(1);
}
EOF
git add src/utils.js
git commit -m "feat: add capitalize utility"

git switch -c feature/validation

cat > src/validation.js << 'EOF'
function isEmail(value) {
  return typeof value === 'string' && value.includes('@');
}

function isRequired(value) {
  return value !== null && value !== undefined && value !== '';
}

module.exports = { isEmail, isRequired };
EOF
git add src/validation.js
git commit -m "feat: add validation module"

git switch main

cat >> src/utils.js << 'EOF'

function truncate(str, len) {
  return str.length > len ? str.slice(0, len) + '...' : str;
}
EOF

cat > src/utils.js << 'UTILS'
function formatDate(date) {
  return date.toISOString().split('T')[0];
}

function capitalize(str) {
  return str.charAt(0).toUpperCase() + str.slice(1);
}

function truncate(str, len) {
  if (typeof str !== 'string') throw new Error('str must be a string');
  return str.length > len ? str.slice(0, len) + '...' : str;
}

module.exports = { formatDate, capitalize, truncate };
UTILS

git add src/utils.js
git commit -m "feat: add truncate utility with type check"

cat > src/validation.js << 'CONFLICT'
function isEmail(value) {
  return typeof value === 'string' && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);
}

module.exports = { isEmail };
CONFLICT
git add src/validation.js
git commit -m "feat: add basic validation placeholder on main"

echo ""
echo "Exercise state:"
git log --oneline --graph --all --decorate
echo ""
echo "Branches:"
git branch -v
echo ""
echo "Ready for Module 03 exercise."
echo "cd $EXERCISE"

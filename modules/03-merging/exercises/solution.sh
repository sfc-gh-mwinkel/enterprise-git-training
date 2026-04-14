#!/usr/bin/env bash
set -euo pipefail

cd "$HOME/git-training-sandbox/ex03"

echo "==> Module 03 Solution"

git switch main
git merge feature/validation || true

cat > src/validation.js << 'EOF'
function isEmail(value) {
  return typeof value === 'string' && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);
}

function isRequired(value) {
  return value !== null && value !== undefined && value !== '';
}

module.exports = { isEmail, isRequired };
EOF

git add src/validation.js
git commit -m "feat: merge validation module"

echo ""
echo "--- After three-way merge ---"
git log --oneline --graph --all --decorate

echo ""
echo "--- Squash comparison ---"
git reset --hard HEAD~1

git switch -c experiment/squash-test main
git merge --squash feature/validation || true
cat > src/validation.js << 'EOF'
function isEmail(value) {
  return typeof value === 'string' && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);
}

function isRequired(value) {
  return value !== null && value !== undefined && value !== '';
}

module.exports = { isEmail, isRequired };
EOF
git add src/validation.js
git commit -m "feat: merge validation module (squashed)"

echo ""
echo "--- Final graph showing all branches ---"
git log --oneline --graph --all --decorate

echo ""
echo "Solution complete."

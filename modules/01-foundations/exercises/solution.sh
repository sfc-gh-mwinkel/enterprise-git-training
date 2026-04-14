#!/usr/bin/env bash
# Module 01 Exercise — Solution
# Run from: ~/git-training-sandbox/ex01

set -euo pipefail
cd "$HOME/git-training-sandbox/ex01"

echo "==> Module 01 Solution"
echo ""

echo "--- Task 1: Configure ---"
git config user.name "Git Trainee"
git config user.email "trainee@example.com"

echo ""
echo "--- Task 2: First commit ---"
git add README.md
git commit -m "docs: initial README"

echo ""
echo "--- Task 3: Interactive staging simulation ---"
# In the real exercise: git add -p app.js
#   - Type 'n' to skip the TODO comment hunk near the top
#   - Type 'y' to stage the stop() function hunk near the bottom
# For this solution, we write the clean (no-TODO) version of app.js before staging.
cat > app.js << 'EOF'
// Application entry point

function start() {
  const env = process.env.NODE_ENV || 'development';
  const port = parseInt(process.env.PORT || '3000', 10);
  const host = process.env.HOST || 'localhost';
  const debug = env === 'development';
  const config = { port, host, env, debug };
  console.log('[INFO] App starting on port', config.port);
  return config;
}

function stop() {
  console.log('[INFO] App stopping');
  return 'stopped';
}

module.exports = { start, stop };
EOF
git add app.js
git commit -m "feat: add stop function"

echo ""
echo "--- Task 4: Remaining commits ---"
git add utils.js
git commit -m "feat: add utility functions"

git add tests/
git commit -m "test: add initial test suite"

echo ""
echo "--- Task 5: Amend last commit message ---"
git commit --amend -m "test: add test suite for app and utils"

echo ""
echo "--- Final history ---"
git log --oneline --graph --decorate

echo ""
echo "--- git blame app.js ---"
git blame app.js

echo ""
echo "--- Commits touching utils.js ---"
git log --oneline -- utils.js

echo ""
echo "--- Task 7: Code archaeology with git log -S ---"
echo "Find when the word 'stop' was introduced:"
git log --oneline -S "stop"

echo ""
echo "Find when 'formatDate' was introduced:"
git log --oneline -S "formatDate"

echo ""
echo "Search commit messages for 'test':"
git log --oneline --grep="test"

echo ""
echo "Solution complete."

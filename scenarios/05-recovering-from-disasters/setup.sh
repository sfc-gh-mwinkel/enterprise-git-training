#!/usr/bin/env bash
set -euo pipefail

SCENARIO="$HOME/git-training-sandbox/scenario05"

echo "==> Setting up Scenario 05: Recovering from Disasters"
rm -rf "$SCENARIO"
mkdir -p "$SCENARIO/src"
cd "$SCENARIO"
git init -b main
git config user.name "Git Trainee"
git config user.email "trainee@example.com"

cat > src/app.js << 'EOF'
function init() { return 'v1'; }
module.exports = { init };
EOF
git add .
git commit -m "feat: v1 init"

cat >> src/app.js << 'EOF'

function configure(opts) { return opts; }
module.exports = { init, configure };
EOF
git add src/app.js
git commit -m "feat: add configure"

cat > src/db.js << 'EOF'
function connect(url) { return { connected: true, url }; }
module.exports = { connect };
EOF
git add src/db.js
git commit -m "feat: add database module"

cat >> src/db.js << 'EOF'

function disconnect() { return { connected: false }; }
module.exports = { connect, disconnect };
EOF
git add src/db.js
git commit -m "feat: add disconnect"

cat > src/api.js << 'EOF'
function get(path) { return { path, data: null }; }
function post(path, body) { return { path, body, created: true }; }
module.exports = { get, post };
EOF
git add src/api.js
git commit -m "feat: add API module"

GOOD_HASH=$(git rev-parse HEAD)
echo "GOOD_HASH=$GOOD_HASH" >> /tmp/scenario05_state

git switch -c experiment/bad-idea
cat > src/app.js << 'EOF'
function init() { return 'broken'; }
module.exports = { init };
EOF
git add src/app.js
git commit -m "experiment: try something"
git commit --allow-empty -m "experiment: more stuff"
git switch main

echo ""
echo "==> State:"
git log --oneline --graph --all --decorate
echo ""
echo "DISASTER SCENARIOS to practice:"
echo ""
echo "  A) You ran: git reset --hard HEAD~3"
echo "     (lost 3 commits: api, disconnect, db)"
echo "     Task: recover using reflog"
echo ""
echo "  B) You accidentally deleted branch 'experiment/bad-idea'"
echo "     Task: recover using reflog"
echo ""
echo "  C) You detached HEAD at an old commit and made changes"
echo "     Task: save those changes with a new branch"
echo ""
echo "cd $SCENARIO"

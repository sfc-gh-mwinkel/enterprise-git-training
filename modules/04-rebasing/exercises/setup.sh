#!/usr/bin/env bash
set -euo pipefail

EXERCISE="$HOME/git-training-sandbox/ex04"

echo "==> Setting up Module 04 exercise at $EXERCISE"

rm -rf "$EXERCISE"
mkdir -p "$EXERCISE/src" "$EXERCISE/tests"
cd "$EXERCISE"
git init -b main
git config user.name "Git Trainee"
git config user.email "trainee@example.com"

cat > src/app.js << 'EOF'
function start() { return 'app started'; }
module.exports = { start };
EOF
git add .
git commit -m "chore: initial setup"

cat > src/utils.js << 'EOF'
function log(msg) { console.log(msg); }
module.exports = { log };
EOF
git add src/utils.js
git commit -m "feat: add logging utility"

cat >> src/app.js << 'EOF'

function stop() { return 'app stopped'; }
EOF
git add src/app.js
git commit -m "feat: add stop function"

git switch -c feature/reporting

cat > src/report.js << 'EOF'
function generateReport() {
  return { title: 'Report', data: [] };
}
module.exports = { generateReport };
EOF
git add src/report.js
git commit -m "wip: start report module"

cat >> src/report.js << 'EOF'

function formatReport(report) {
  return JSON.stringify(report);
}
EOF
git add src/report.js
git commit -m "wip: add format function"

cat >> src/report.js << 'EOF'

function exportReport(report, format) {
  if (format === 'json') return formatReport(report);
  return report.title;
}
EOF
git add src/report.js
git commit -m "wip: add export function"

cat > src/report.js << 'EOF'
function generateReport(title) {
  return { title: title || 'Untitled', data: [], createdAt: new Date() };
}

function formatReport(report) {
  return JSON.stringify(report, null, 2);
}

function exportReport(report, format) {
  if (format === 'json') return formatReport(report);
  if (format === 'csv') return `title,data\n${report.title},${report.data.join(';')}`;
  throw new Error(`Unknown format: ${format}`);
}

module.exports = { generateReport, formatReport, exportReport };
EOF
git add src/report.js
git commit -m "wip working on report still"

cat > tests/report.test.js << 'EOF'
const { generateReport, exportReport } = require('../src/report');
const r = generateReport('Sales Q1');
console.assert(r.title === 'Sales Q1', 'title set correctly');
const json = exportReport(r, 'json');
console.assert(json.includes('Sales Q1'), 'JSON export works');
console.log('Report tests passed.');
EOF
git add tests/report.test.js
git commit -m "test: add report tests"

git switch main

echo ""
echo "Exercise state:"
git log --oneline --graph --all --decorate
echo ""
echo "feature/reporting has 5 commits (4 WIP + 1 test)"
echo "Your task: use interactive rebase to collapse them into 2 clean commits"
echo ""
echo "cd $EXERCISE"

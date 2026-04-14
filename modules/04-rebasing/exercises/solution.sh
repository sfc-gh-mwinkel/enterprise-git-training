#!/usr/bin/env bash
set -euo pipefail

cd "$HOME/git-training-sandbox/ex04"

echo "==> Module 04 Solution (non-interactive — scripted equivalent)"

git switch feature/reporting

MAIN_TIP=$(git rev-parse main)

git switch -c feature/reporting-clean "$MAIN_TIP"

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
mkdir -p tests
git add src/report.js
git commit -m "feat: add report module with generate, format, and export"

cat > tests/report.test.js << 'EOF'
const { generateReport, exportReport } = require('../src/report');
const r = generateReport('Sales Q1');
console.assert(r.title === 'Sales Q1', 'title set correctly');
const json = exportReport(r, 'json');
console.assert(json.includes('Sales Q1'), 'JSON export works');
console.log('Report tests passed.');
EOF
git add tests/report.test.js
git commit -m "test: add report module tests"

echo ""
echo "--- Clean branch history ---"
git log --oneline --graph --all --decorate

echo ""
echo "--- Commits on feature branch only ---"
git log --oneline main..feature/reporting-clean

echo ""
echo "--- Show feat commit ---"
git show HEAD~1 --stat

echo ""
echo "--- Show test commit ---"
git show HEAD --stat

echo ""
echo "Note: In practice you would use 'git rebase -i HEAD~5' interactively."
echo "This script demonstrates the equivalent clean end state."

echo ""
echo "--- Task 6: Force-push with lease simulation ---"
git switch main
echo "// simulated remote update" >> src/app.js
git add src/app.js
git commit -m "refactor: update app entry point"
MAIN_HASH=$(git rev-parse HEAD)

git switch feature/reporting-clean
git rebase main

echo ""
echo "After rebase onto updated main:"
git log --oneline --graph --all --decorate -6

echo ""
echo "Safe push command (what you would run against a real remote):"
echo "  git push --force-with-lease origin feature/reporting-clean"
echo ""
echo "This only succeeds if no one else pushed to the remote branch since your"
echo "last fetch — protecting against overwriting others' work."

git switch main
git reset --hard "$MAIN_HASH~1" 2>/dev/null || true

echo ""
echo "Solution complete."

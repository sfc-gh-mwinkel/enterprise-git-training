#!/usr/bin/env bash
set -euo pipefail

SCENARIO="$HOME/git-training-sandbox/scenario03"

echo "==> Setting up Scenario 03: Untangling Messy History"
rm -rf "$SCENARIO"
mkdir -p "$SCENARIO/src" "$SCENARIO/tests"
cd "$SCENARIO"
git init -b main
git config user.name "Git Trainee"
git config user.email "trainee@example.com"

cat > src/app.js << 'EOF'
function start() { return 'started'; }
module.exports = { start };
EOF
git add .
git commit -m "chore: initial"

git switch -c feature/search

cat > src/search.js << 'EOF'
function search(query, items) { return items; }
module.exports = { search };
EOF
git add src/search.js
git commit -m "wip"

cat > src/search.js << 'EOF'
function search(query, items) {
  return items.filter(i => i.includes(query));
}
module.exports = { search };
EOF
git add src/search.js
git commit -m "wip: filter works"

cat >> src/search.js << 'EOF'

function highlight(text, query) {
  return text.replace(query, `[${query}]`);
}
module.exports = { search, highlight };
EOF
git add src/search.js
git commit -m "wip highlight"

cat > src/search.js << 'EOF'
function search(query, items) {
  if (!query) return items;
  return items.filter(i => i.toLowerCase().includes(query.toLowerCase()));
}

function highlight(text, query) {
  return text.replace(new RegExp(query, 'gi'), `[${query}]`);
}

module.exports = { search, highlight };
EOF
git add src/search.js
git commit -m "done almost"

cat > src/index_builder.js << 'EOF'
function buildIndex(items) {
  return items.reduce((idx, item) => {
    item.split(' ').forEach(word => {
      idx[word] = (idx[word] || []).concat(item);
    });
    return idx;
  }, {});
}
module.exports = { buildIndex };
EOF
git add src/index_builder.js
git commit -m "feat: add index builder"

cat > tests/search.test.js << 'EOF'
const { search, highlight } = require('../src/search');
console.assert(search('hello', ['hello world', 'goodbye']).length === 1, 'search works');
console.assert(highlight('hello world', 'hello') === '[hello] world', 'highlight works');
console.log('Search tests passed.');
EOF
git add tests/
git commit -m "tests"

git switch main

echo ""
echo "==> Branch state:"
git log --oneline --graph --all --decorate
echo ""
echo "feature/search has 6 commits: 5 WIP/noise + 1 indexBuilder + 1 tests"
echo ""
echo "TASK: Use interactive rebase to produce exactly 3 clean commits:"
echo "  1. feat: add search module with filter and highlight"
echo "  2. feat: add index builder"
echo "  3. test: add search module tests"
echo ""
echo "cd $SCENARIO"

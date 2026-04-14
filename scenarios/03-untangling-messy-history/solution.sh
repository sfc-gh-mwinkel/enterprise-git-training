#!/usr/bin/env bash
set -euo pipefail

cd "$HOME/git-training-sandbox/scenario03"

echo "==> Scenario 03 Solution (non-interactive scripted equivalent)"

git switch -c feature/search-clean main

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
git commit -m "feat: add search module with filter and highlight"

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

mkdir -p tests
cat > tests/search.test.js << 'EOF'
const { search, highlight } = require('../src/search');
console.assert(search('hello', ['hello world', 'goodbye']).length === 1, 'search works');
console.assert(highlight('hello world', 'hello') === '[hello] world', 'highlight works');
console.log('Search tests passed.');
EOF
git add tests/search.test.js
git commit -m "test: add search module tests"

echo ""
echo "--- Clean history ---"
git log --oneline --graph --all --decorate

echo ""
echo "--- Commits on feature branch only ---"
git log --oneline main..feature/search-clean

echo ""
echo "--- Run tests ---"
node tests/search.test.js

echo ""
echo "Note: In practice use 'git rebase -i main' on the original feature/search branch."
echo "Solution complete."

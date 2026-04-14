#!/usr/bin/env bash
set -euo pipefail

cd "$HOME/git-training-sandbox/ex08"

echo "==> Module 08 Solution (git bisect)"

echo ""
echo "--- Verify bug is present ---"
node -e "const {sum} = require('./src/calc'); console.log('sum([1,2,3,4,5]) =', sum([1,2,3,4,5]));"
./test-regression.sh || echo "(expected failure: sum is broken)"

echo ""
echo "--- Starting bisect ---"
git bisect start
git bisect bad HEAD
git bisect good good-start

echo ""
echo "--- Running automated bisect ---"
git bisect run ./test-regression.sh

echo ""
echo "--- The culprit commit ---"
git show refs/bisect/bad

git bisect reset

echo ""
echo "--- Fixing the bug ---"
sed -i.bak 's/let total = 1;/let total = 0;/' src/calc.js && rm -f src/calc.js.bak
git add src/calc.js
git commit -m "fix: correct sum initialization (was 1, should be 0)"

echo ""
echo "--- Verify fix ---"
node -e "const {sum} = require('./src/calc'); console.log('sum([1,2,3,4,5]) =', sum([1,2,3,4,5]));"
./test-regression.sh

echo ""
echo "Solution complete."

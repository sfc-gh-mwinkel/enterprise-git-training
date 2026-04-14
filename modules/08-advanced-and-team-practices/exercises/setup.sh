#!/usr/bin/env bash
set -euo pipefail

EXERCISE="$HOME/git-training-sandbox/ex08"

echo "==> Setting up Module 08 exercise (git bisect) at $EXERCISE"
rm -rf "$EXERCISE"
mkdir -p "$EXERCISE/src"
cd "$EXERCISE"
git init -b main
git config user.name "Git Trainee"
git config user.email "trainee@example.com"

cat > src/calc.js << 'EOF'
function sum(numbers) {
  return numbers.reduce((a, b) => a + b, 0);
}

function multiply(a, b) {
  return a * b;
}

module.exports = { sum, multiply };
EOF

cat > test-regression.sh << 'TESTSCRIPT'
#!/bin/sh
# Returns 0 if sum() works correctly, 1 if broken
node -e "
const { sum } = require('./src/calc');
const result = sum([1, 2, 3, 4, 5]);
if (result !== 15) {
  process.stderr.write('FAIL: sum([1,2,3,4,5]) = ' + result + ', expected 15\n');
  process.exit(1);
}
process.stdout.write('PASS: sum = ' + result + '\n');
process.exit(0);
"
TESTSCRIPT
chmod +x test-regression.sh

git add .
git commit -m "feat: add sum and multiply functions"
git tag good-start

sed -i.bak '/^module\.exports/d' src/calc.js && rm -f src/calc.js.bak
cat >> src/calc.js << 'EOF'

function average(numbers) {
  return sum(numbers) / numbers.length;
}
module.exports = { sum, multiply, average };
EOF
git add src/calc.js
git commit -m "feat: add average function"

sed -i.bak '/^module\.exports/d' src/calc.js && rm -f src/calc.js.bak
cat >> src/calc.js << 'EOF'

function max(numbers) {
  return Math.max(...numbers);
}
module.exports = { sum, multiply, average, max };
EOF
git add src/calc.js
git commit -m "feat: add max function"

cat > src/calc.js << 'EOF'
function sum(numbers) {
  let total = 0;
  for (let i = 0; i < numbers.length; i++) {
    total += numbers[i];
  }
  return total;
}

function multiply(a, b) {
  return a * b;
}

function average(numbers) {
  return sum(numbers) / numbers.length;
}

function max(numbers) {
  return Math.max(...numbers);
}

module.exports = { sum, multiply, average, max };
EOF
git add src/calc.js
git commit -m "refactor: rewrite sum using for loop"

sed -i.bak '/^module\.exports/d' src/calc.js && rm -f src/calc.js.bak
cat >> src/calc.js << 'EOF'

function min(numbers) {
  return Math.min(...numbers);
}
module.exports = { sum, multiply, average, max, min };
EOF
git add src/calc.js
git commit -m "feat: add min function"

cat > src/calc.js << 'EOF'
function sum(numbers) {
  let total = 1;
  for (let i = 0; i < numbers.length; i++) {
    total += numbers[i];
  }
  return total;
}

function multiply(a, b) {
  return a * b;
}

function average(numbers) {
  return sum(numbers) / numbers.length;
}

function max(numbers) {
  return Math.max(...numbers);
}

function min(numbers) {
  return Math.min(...numbers);
}

module.exports = { sum, multiply, average, max, min };
EOF
git add src/calc.js
git commit -m "perf: optimize sum initialization"

sed -i.bak '/^module\.exports/d' src/calc.js && rm -f src/calc.js.bak
cat >> src/calc.js << 'EOF'

function range(numbers) {
  return max(numbers) - min(numbers);
}
module.exports = { sum, multiply, average, max, min, range };
EOF
git add src/calc.js
git commit -m "feat: add range function"

sed -i.bak '/^module\.exports/d' src/calc.js && rm -f src/calc.js.bak
cat >> src/calc.js << 'EOF'

function variance(numbers) {
  const avg = average(numbers);
  return sum(numbers.map(n => Math.pow(n - avg, 2))) / numbers.length;
}
module.exports = { sum, multiply, average, max, min, range, variance };
EOF
git add src/calc.js
git commit -m "feat: add variance function"

echo ""
echo "==> Exercise ready!"
echo "Current state: sum() is BROKEN (returns wrong value)"
echo ""
echo "Commits:"
git log --oneline
echo ""
echo "The 'good-start' tag marks a known-good commit."
echo "Your task: use 'git bisect run ./test-regression.sh' to find the culprit."
echo ""
echo "cd $EXERCISE"

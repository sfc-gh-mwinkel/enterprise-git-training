#!/usr/bin/env bash
set -euo pipefail

EXERCISE_DIR="$HOME/git-training-sandbox/ex01"

echo "==> Setting up Module 01 exercise at $EXERCISE_DIR"

rm -rf "$EXERCISE_DIR"
mkdir -p "$EXERCISE_DIR/tests"
cd "$EXERCISE_DIR"
git init -b main
git config user.name "Git Trainee"
git config user.email "trainee@example.com"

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

module.exports = { start };
EOF
git add app.js
git commit -m "chore: initial project setup"

cat > app.js << 'EOF'
// Application entry point

// TODO: add input validation
// if (typeof options !== 'object') throw new TypeError('options must be an object');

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

cat > README.md << 'EOF'
# Training App

A sample application used for git training exercises.
EOF

cat > utils.js << 'EOF'
function formatDate(date) {
  return date.toISOString().split('T')[0];
}

function slugify(str) {
  return str.toLowerCase().replace(/\s+/g, '-');
}

module.exports = { formatDate, slugify };
EOF

cat > tests/app.test.js << 'EOF'
const { start, stop } = require('../app');
const { formatDate, slugify } = require('../utils');

const config = start();
console.assert(config.port === 3000, 'config.port should be 3000');
console.assert(stop() === 'stopped', 'stop should return "stopped"');
console.assert(
  formatDate(new Date('2024-01-15T00:00:00Z')) === '2024-01-15',
  'formatDate should return YYYY-MM-DD'
);
console.assert(
  slugify('Hello World') === 'hello-world',
  'slugify should lowercase and hyphenate'
);
console.log('All assertions passed.');
EOF

echo ""
echo "Exercise repo ready at: $EXERCISE_DIR"
echo "Files created:"
echo "  README.md             (untracked, ready to commit)"
echo "  app.js                (tracked and modified — use git add -p for interactive staging)"
echo "  utils.js              (untracked, ready to commit)"
echo "  tests/app.test.js     (untracked, ready to commit)"
echo ""
echo "Run: cd $EXERCISE_DIR"
echo "Then follow: modules/01-foundations/exercises/README.md"

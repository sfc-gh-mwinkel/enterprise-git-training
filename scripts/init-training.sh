#!/usr/bin/env bash
set -euo pipefail

SANDBOX="$HOME/git-training-sandbox"
ORIGIN="$SANDBOX/sandbox-origin.git"
WORKSPACE="$SANDBOX/sandbox-workspace"

echo "==> Setting up git training sandbox at $SANDBOX"

if [ -d "$WORKSPACE" ]; then
  echo "WARNING: $WORKSPACE already exists. Remove it first to start fresh:"
  echo "  rm -rf $SANDBOX"
  exit 1
fi

mkdir -p "$SANDBOX"

echo "--> Creating bare remote repository (sandbox-origin.git)"
git init --bare "$ORIGIN" -b main

echo "--> Cloning workspace from bare remote"
git clone "$ORIGIN" "$WORKSPACE"

cd "$WORKSPACE"

git config user.email "trainee@example.com"
git config user.name "Git Trainee"

echo "--> Creating sample project structure"
mkdir -p src tests

cat > src/app.js << 'APPJS'
// Simple web app entry point
const { createServer } = require('./server');
const { logger } = require('./utils');

const PORT = process.env.PORT || 3000;

const server = createServer();

server.listen(PORT, () => {
  logger.info(`Server running on port ${PORT}`);
});
APPJS

cat > src/server.js << 'SERVERJS'
// Server factory
function createServer() {
  const handlers = [];

  return {
    use(handler) {
      handlers.push(handler);
    },
    listen(port, callback) {
      if (callback) callback();
    },
    handlers,
  };
}

module.exports = { createServer };
SERVERJS

cat > src/utils.js << 'UTILSJS'
// Shared utilities
const logger = {
  info(msg) {
    console.log(`[INFO] ${new Date().toISOString()} - ${msg}`);
  },
  error(msg) {
    console.error(`[ERROR] ${new Date().toISOString()} - ${msg}`);
  },
  warn(msg) {
    console.warn(`[WARN] ${new Date().toISOString()} - ${msg}`);
  },
};

function formatDate(date) {
  return date.toISOString().split('T')[0];
}

module.exports = { logger, formatDate };
UTILSJS

cat > tests/app.test.js << 'TESTJS'
// Basic test suite
const { createServer } = require('../src/server');
const { formatDate } = require('../src/utils');

function assert(condition, message) {
  if (!condition) throw new Error(`FAIL: ${message}`);
  console.log(`PASS: ${message}`);
}

// Test createServer
const server = createServer();
assert(typeof server.listen === 'function', 'server has listen method');
assert(typeof server.use === 'function', 'server has use method');
assert(Array.isArray(server.handlers), 'server has handlers array');

// Test formatDate
const d = new Date('2024-03-15T00:00:00.000Z');
assert(formatDate(d) === '2024-03-15', 'formatDate returns YYYY-MM-DD');

console.log('\nAll tests passed.');
TESTJS

cat > package.json << 'PKGJSON'
{
  "name": "training-app",
  "version": "0.1.0",
  "description": "Sample app for git training exercises",
  "main": "src/app.js",
  "scripts": {
    "start": "node src/app.js",
    "test": "node tests/app.test.js"
  }
}
PKGJSON

cat > .gitignore << 'GITIGNORE'
node_modules/
.DS_Store
*.log
GITIGNORE

echo "--> Creating initial commit history"

git add .
git commit -m "chore: initial project scaffold"

sed -i.bak '/^module\.exports/d' src/utils.js && rm -f src/utils.js.bak
cat >> src/utils.js << 'EXTRAUTILS'

function slugify(str) {
  return str.toLowerCase().replace(/\s+/g, '-').replace(/[^\w-]/g, '');
}

module.exports = { logger, formatDate, slugify };
EXTRAUTILS

git add src/utils.js
git commit -m "feat: add slugify utility function"

cat > src/config.js << 'CONFIGJS'
// Application configuration
const config = {
  env: process.env.NODE_ENV || 'development',
  port: parseInt(process.env.PORT || '3000', 10),
  logLevel: process.env.LOG_LEVEL || 'info',
};

module.exports = { config };
CONFIGJS

git add src/config.js
git commit -m "feat: add config module"

sed -i.bak "s/const PORT = process.env.PORT || 3000;/const { config } = require('.\/config');/" src/app.js
sed -i.bak "s/server.listen(PORT,/server.listen(config.port,/" src/app.js
rm -f src/app.js.bak
git add src/app.js
git commit -m "refactor: use config module in app entry point"

cat > src/router.js << 'ROUTERJS'
// Simple request router
class Router {
  constructor() {
    this.routes = [];
  }

  get(path, handler) {
    this.routes.push({ method: 'GET', path, handler });
  }

  post(path, handler) {
    this.routes.push({ method: 'POST', path, handler });
  }

  match(method, path) {
    return this.routes.find(
      (r) => r.method === method && r.path === path
    );
  }
}

module.exports = { Router };
ROUTERJS

git add src/router.js
git commit -m "feat: add Router class"

cat >> tests/app.test.js << 'ROUTERTEST'

// Test Router
const { Router } = require('../src/router');
const router = new Router();
router.get('/health', () => 'ok');
const route = router.match('GET', '/health');
assert(route !== undefined, 'router matches GET /health');
assert(typeof route.handler === 'function', 'matched route has handler');
ROUTERTEST

git add tests/app.test.js
git commit -m "test: add Router tests"

cat > CHANGELOG.md << 'CHANGELOG'
# Changelog

## Unreleased

### Added
- Router class for request routing
- Config module for centralized configuration
- slugify utility function

### Changed
- App entry point now uses config module

## 0.1.0 - Initial release
CHANGELOG

git add CHANGELOG.md
git commit -m "docs: add CHANGELOG"

echo "--> Creating feature branch with additional commits"

git switch -c feature/auth
cat > src/auth.js << 'AUTHJS'
// Authentication helpers
function validateToken(token) {
  if (!token || typeof token !== 'string') return false;
  return token.startsWith('Bearer ') && token.length > 10;
}

function extractToken(authHeader) {
  if (!authHeader) return null;
  return authHeader.replace('Bearer ', '');
}

module.exports = { validateToken, extractToken };
AUTHJS

git add src/auth.js
git commit -m "feat: add auth module with token validation"

cat >> tests/app.test.js << 'AUTHTEST'

// Test auth
const { validateToken, extractToken } = require('../src/auth');
assert(validateToken('Bearer abc123xyz') === true, 'validateToken accepts valid token');
assert(validateToken('') === false, 'validateToken rejects empty string');
assert(extractToken('Bearer mytoken') === 'mytoken', 'extractToken strips Bearer prefix');
AUTHTEST

git add tests/app.test.js
git commit -m "test: add auth module tests"

git switch main

echo "--> Pushing all branches to remote"
git push origin main
git push origin feature/auth

echo ""
echo "======================================================"
echo "  Sandbox created successfully!"
echo "======================================================"
echo ""
echo "  Remote:    $ORIGIN"
echo "  Workspace: $WORKSPACE"
echo ""
echo "  Branches:"
git -C "$WORKSPACE" branch -a
echo ""
echo "  Commit history (main):"
git -C "$WORKSPACE" log --oneline
echo ""
echo "  Ready to begin Module 01."
echo "  See: $(dirname "$0")/../modules/01-foundations/README.md"

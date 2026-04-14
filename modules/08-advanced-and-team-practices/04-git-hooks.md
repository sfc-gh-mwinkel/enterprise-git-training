# Lesson 8.4: Git Hooks

## Learning Objectives

By the end of this lesson you will be able to:
- List the most useful git hooks and their trigger points
- Write a `pre-commit` hook that runs a linter
- Write a `commit-msg` hook that enforces Conventional Commits
- Share hooks with your team using `.githooks/` and `core.hooksPath`

---

## Prerequisites

- **Completed:** Lesson 8.3 — Submodules

---

## 4.1 What Are Git Hooks?

Git hooks are scripts in `.git/hooks/` that git executes automatically at specific points in a workflow. They enforce quality gates locally — before code reaches the remote.

Hooks are NOT tracked by git (they live in `.git/` which is never committed). To activate a sample hook, rename it (remove `.sample`).

> **Key concept:** Hooks are a local quality gate — they can be bypassed with `--no-verify`. They are a convenience tool, not a security control. For enforceable rules, rely on CI/CD.

---

## 4.2 Common Hooks

| Hook | Trigger | Common Use |
|------|---------|-----------|
| `pre-commit` | Before commit is created | Run linter, formatter |
| `commit-msg` | After message is entered | Enforce message format |
| `post-commit` | After commit created | Notifications, logging |
| `pre-push` | Before push to remote | Run full test suite |
| `post-merge` | After merge completes | `npm install` if package.json changed |
| `pre-rebase` | Before rebase starts | Warn about protected branches |

---

## 4.3 `pre-commit` Hook

```bash
cat > .git/hooks/pre-commit << 'EOF'
#!/bin/sh
# Run linter on staged JS files before every commit

STAGED_FILES=$(git diff --cached --name-only --diff-filter=ACM | grep '\.js$')
if [ -n "$STAGED_FILES" ]; then
  echo "Running eslint on staged files..."
  echo "$STAGED_FILES" | xargs eslint
  if [ $? -ne 0 ]; then
    echo "ESLint failed. Commit aborted."
    exit 1
  fi
fi

exit 0
EOF
chmod +x .git/hooks/pre-commit
```

**Try it:**
```bash
cd ~/git-training-sandbox/sandbox-workspace
# Create the hook and test it:
cat > .git/hooks/pre-commit << 'EOF'
#!/bin/sh
echo "pre-commit hook running..."
exit 0
EOF
chmod +x .git/hooks/pre-commit
echo "test" >> src/app.js
git add src/app.js && git commit -m "test: hook"
git reset --hard HEAD~1    # undo the test commit
```

---

## 4.4 `commit-msg` Hook — Enforce Conventional Commits

```bash
cat > .git/hooks/commit-msg << 'EOF'
#!/bin/sh
MSG=$(cat "$1")
PATTERN="^(feat|fix|docs|style|refactor|test|chore|perf|ci|build|revert)(\(.+\))?: .{1,100}$"

if ! echo "$MSG" | head -1 | grep -qE "$PATTERN"; then
  echo ""
  echo "ERROR: Commit message does not follow Conventional Commits format."
  echo "Expected: type(scope): description"
  echo "Example:  feat(auth): add token refresh endpoint"
  echo "Types: feat, fix, docs, style, refactor, test, chore, perf, ci, build, revert"
  echo ""
  echo "Your message: $MSG"
  exit 1
fi

exit 0
EOF
chmod +x .git/hooks/commit-msg
```

---

## 4.5 `post-merge` Hook — Auto-Install Dependencies

```bash
cat > .git/hooks/post-merge << 'EOF'
#!/bin/sh
CHANGED=$(git diff-tree -r --name-only --no-commit-id ORIG_HEAD HEAD)

if echo "$CHANGED" | grep -q "package.json"; then
  echo "package.json changed — running npm install"
  npm install
fi
EOF
chmod +x .git/hooks/post-merge
```

---

## 4.6 Sharing Hooks with the Team

Since `.git/hooks/` is not tracked, hooks cannot be pushed to the remote. Solutions:

### Option 1: Store in repo, configure hooksPath

```bash
mkdir -p .githooks
# Put hooks here — this directory IS tracked by git
git config core.hooksPath .githooks
```

### Option 2: Husky (Node.js projects)

```bash
npm install --save-dev husky
npx husky init
# .husky/pre-commit is tracked and committed
```

### Option 3: pre-commit (Python ecosystem)

```bash
pip install pre-commit
# .pre-commit-config.yaml is tracked and committed
pre-commit install
```

---

## 4.7 Bypassing Hooks

```bash
git commit --no-verify -m "emergency: skip hooks for hotfix"
git push --no-verify
```

Hooks can be bypassed — they are enforced by convention, not by git itself.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| `.git/hooks/` | Untracked scripts that run at git lifecycle points |
| `pre-commit` | Run linting/formatting before a commit is created |
| `commit-msg` | Enforce message format |
| `core.hooksPath` | Share hooks by pointing git to a tracked directory |
| `--no-verify` | Bypass hooks — for emergencies only |

---

## Further Reading

- [Customizing Git - Git Hooks](https://git-scm.com/book/en/v2/Customizing-Git-Git-Hooks) — complete hooks guide
- [Husky](https://typicode.github.io/husky/) — Node.js hook management
- [pre-commit](https://pre-commit.com/) — Python hook framework

---

**Previous:** [8.3 Submodules](03-submodules.md) | **Next:** [8.5 Bisect](05-bisect.md)

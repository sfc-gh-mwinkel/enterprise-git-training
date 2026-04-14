# Module 07 Exercise — Enterprise Branch Strategies

## Goal

Simulate a complete GitFlow release and hotfix cycle from start to finish.

## Setup

```bash
bash modules/07-enterprise-branch-strategies/exercises/setup.sh
cd ~/git-training-sandbox/ex07
```

After setup, you have:
- `main` with `v0.1.0` tag
- `develop` with auth and payment modules merged
- No active feature or release branches

---

## Tasks

### Task 1 — Cut the Release Branch

Create a `release/1.0.0` branch from `develop`:

```bash
git switch develop
git switch -c release/1.0.0
```

Update the version in `src/app.js`:
```bash
# Edit src/app.js: change VERSION = '0.1.0' to VERSION = '1.0.0'
sed -i '' "s/0.1.0/1.0.0/" src/app.js    # macOS
# OR edit manually

git add src/app.js
git commit -m "chore: bump version to 1.0.0"
```

Add a CHANGELOG:
```bash
cat > CHANGELOG.md << 'EOF'
# Changelog

## [1.0.0] - $(date +%Y-%m-%d)

### Added
- User authentication module
- Payment processing module (charge and refund)
EOF
git add CHANGELOG.md
git commit -m "docs: add CHANGELOG for 1.0.0"
```

---

### Task 2 — Merge Release to Main and Tag

```bash
git switch main
git merge --no-ff release/1.0.0 -m "chore: release v1.0.0"
git tag -a v1.0.0 -m "Release version 1.0.0"
git log --oneline --graph --all --decorate
```

Verify the tag:
```bash
git show v1.0.0
```

---

### Task 3 — Merge Release Back to Develop

```bash
git switch develop
git merge --no-ff release/1.0.0 -m "chore: merge release/1.0.0 back to develop"
git branch -d release/1.0.0
```

---

### Task 4 — Create a Hotfix

A critical bug is found in production (v1.0.0). The `charge()` function doesn't validate the amount:

```bash
git switch main
git switch -c hotfix/1.0.1
```

Fix the bug:
```bash
# Edit src/payment.js — add validation to charge()
cat > src/payment.js << 'EOF'
function charge(amount) {
  if (!amount || amount <= 0) throw new Error('Invalid amount');
  return { success: true, amount };
}

function refund(transactionId) { return { refunded: transactionId }; }

module.exports = { charge, refund };
EOF
git add src/payment.js
git commit -m "fix: validate charge amount in payment module"
```

Bump patch version:
```bash
sed -i '' "s/1.0.0/1.0.1/" src/app.js   # macOS
git add src/app.js
git commit -m "chore: bump version to 1.0.1"
```

---

### Task 5 — Complete the Hotfix

Merge to main and tag:
```bash
git switch main
git merge --no-ff hotfix/1.0.1 -m "chore: hotfix v1.0.1"
git tag -a v1.0.1 -m "Hotfix release 1.0.1"
```

CRITICAL — merge back to develop:
```bash
git switch develop
git merge --no-ff hotfix/1.0.1 -m "chore: merge hotfix/1.0.1 to develop"
git branch -d hotfix/1.0.1
```

---

### Task 6 — Review the Full History

```bash
git log --oneline --graph --all --decorate
git tag -l
```

You should see:
- `v0.1.0` — initial tag
- `v1.0.0` — release tag
- `v1.0.1` — hotfix tag
- Clear merge commits showing the GitFlow lifecycle

---

## Success Criteria

- [ ] `git tag -l` shows `v0.1.0`, `v1.0.0`, `v1.0.1`
- [ ] `main` branch contains all 3 tagged commits
- [ ] `develop` contains the hotfix (the validation fix)
- [ ] No `release/*` or `hotfix/*` branches remain (`git branch`)
- [ ] `git log --graph --oneline --all` shows the GitFlow branch structure

## Solution

See [solution.sh](solution.sh)

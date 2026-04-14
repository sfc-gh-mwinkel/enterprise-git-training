# Lesson 7.6: Hotfix Workflow and Module Exercises

## Learning Objectives

By the end of this lesson you will be able to:
- Execute a hotfix in GitFlow, GitHub Flow, and TBD
- Apply the hotfix checklist to ensure nothing is missed
- Complete the Module 07 GitFlow simulation exercise

---

## Prerequisites

- **Completed:** Lessons 7.1–7.5

---

## 6.1 What Is a Hotfix?

A hotfix is an emergency fix for a critical production bug that cannot wait for the next planned release. Requirements:

1. Fix only the specific bug — no unrelated changes
2. Get to production as fast as possible
3. Propagate the fix to all active development branches
4. Tag a new patch release

---

## 6.2 Hotfix in GitFlow

```bash
# Production is at v1.2.0 (tagged on main)
git switch main
git switch -c hotfix/1.2.1

echo "if (!amount || amount <= 0) throw new Error('invalid amount');" >> src/payment.js
git add src/payment.js
git commit -m "fix: resolve null pointer in payment processing"
echo "1.2.1" > VERSION && git add VERSION
git commit -m "chore: bump version to 1.2.1"

# Merge to main and tag
git switch main
git merge --no-ff hotfix/1.2.1 -m "chore: hotfix v1.2.1"
git tag -a v1.2.1 -m "Hotfix release 1.2.1"

# CRITICAL: merge back to develop
git switch develop
git merge --no-ff hotfix/1.2.1 -m "chore: merge hotfix/1.2.1 to develop"

# If a release branch is active, merge there too:
# git switch release/1.3.0
# git merge --no-ff hotfix/1.2.1

git branch -d hotfix/1.2.1
git push origin main develop --tags
```

> **Key concept:** If you forget to merge the hotfix back to `develop`, the bug will reappear in the next release. This is the most common GitFlow mistake. Always merge to BOTH.

---

## 6.3 Hotfix in GitHub Flow

```bash
git switch main
git pull origin main
git switch -c hotfix/null-pointer-payment

echo "if (!amount || amount <= 0) throw new Error('invalid amount');" >> src/payment.js
git add src/payment.js
git commit -m "fix: resolve null pointer in payment processing"
git push -u origin hotfix/null-pointer-payment

# Open a PR to main (expedited review)
# Merge after approval

git switch main && git pull origin main
git tag -a v1.2.1 -m "Hotfix 1.2.1"
git push origin v1.2.1
# (CI/CD deploys automatically)
```

---

## 6.4 Hotfix in TBD

```bash
git switch main
git pull origin main
git switch -c fix/null-pointer-payment

echo "if (!amount || amount <= 0) throw new Error('invalid amount');" >> src/payment.js
git add src/payment.js
git commit -m "fix: resolve null pointer in payment processing"
git push -u origin fix/null-pointer-payment
# (fast PR review, merge to main — CI/CD deploys automatically)

# If needed, backport to a release branch:
HOTFIX_HASH=$(git rev-parse HEAD)
git switch release/1.2
git cherry-pick -x "$HOTFIX_HASH"
git tag -a v1.2.1 -m "Hotfix 1.2.1"
git push origin release/1.2 v1.2.1
```

---

## 6.5 Hotfix Checklist

```
[ ] Hotfix branch created from the correct base (main or release tag)
[ ] Fix is minimal and targeted — no unrelated changes
[ ] Tests added/updated for the bug
[ ] Version bumped (patch increment)
[ ] CHANGELOG updated
[ ] PR reviewed (expedited but not skipped)
[ ] Merged to main (or release branch)
[ ] Tagged as a new patch release
[ ] Merged back to develop (GitFlow) or verified main is synced (others)
[ ] Deployed to production
[ ] Hotfix branch deleted
[ ] Team notified (incident report, release notes)
```

---

## 6.6 Module 07 Exercises

### Setup

```bash
bash modules/07-enterprise-branch-strategies/exercises/setup.sh
cd ~/git-training-sandbox/ex07
```

After setup you have:
- `main` with a `v0.1.0` tag
- `develop` with auth and payment modules merged
- No active feature or release branches

---

### Task 1 — Cut the Release Branch

```bash
git switch develop
git switch -c release/1.0.0

sed -i '' "s/0.1.0/1.0.0/" src/app.js   # macOS
git add src/app.js && git commit -m "chore: bump version to 1.0.0"

cat > CHANGELOG.md << EOF
# Changelog

## [1.0.0] - $(date +%Y-%m-%d)

### Added
- User authentication module
- Payment processing module (charge and refund)
EOF
git add CHANGELOG.md && git commit -m "docs: add CHANGELOG for 1.0.0"
```

---

### Task 2 — Merge Release to Main and Tag

```bash
git switch main
git merge --no-ff release/1.0.0 -m "chore: release v1.0.0"
git tag -a v1.0.0 -m "Release version 1.0.0"
git log --oneline --graph --all --decorate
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

A critical bug: the `charge()` function doesn't validate the amount.

```bash
git switch main
git switch -c hotfix/1.0.1

cat > src/payment.js << 'EOF'
function charge(amount) {
  if (!amount || amount <= 0) throw new Error('Invalid amount');
  return { success: true, amount };
}

function refund(transactionId) { return { refunded: transactionId }; }

module.exports = { charge, refund };
EOF
git add src/payment.js && git commit -m "fix: validate charge amount in payment module"

sed -i '' "s/1.0.0/1.0.1/" src/app.js
git add src/app.js && git commit -m "chore: bump version to 1.0.1"
```

---

### Task 5 — Complete the Hotfix

```bash
git switch main
git merge --no-ff hotfix/1.0.1 -m "chore: hotfix v1.0.1"
git tag -a v1.0.1 -m "Hotfix release 1.0.1"

# CRITICAL: merge back to develop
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

You should see: `v0.1.0`, `v1.0.0`, `v1.0.1` — and the GitFlow branch structure clearly visible in the graph.

---

### Success Criteria

- [ ] `git tag -l` shows `v0.1.0`, `v1.0.0`, `v1.0.1`
- [ ] `main` contains all three tagged commits
- [ ] `develop` contains the hotfix (the validation fix)
- [ ] No `release/*` or `hotfix/*` branches remain

### Solution

See [`exercises/solution.sh`](exercises/solution.sh) for the scripted equivalent.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Hotfix base | Always cut from `main` (or the release tag), not from `develop` |
| Double merge | Hotfix must merge to BOTH `main` AND `develop` in GitFlow |
| Patch tag | Every hotfix gets a new patch release tag |
| Checklist | Follow the full hotfix checklist — production communication included |

---

## Further Reading

- [GitFlow hotfix](https://nvie.com/posts/a-successful-git-branching-model/#hotfix-branches) — original hotfix documentation
- [Coordinating hotfixes](https://www.atlassian.com/git/tutorials/comparing-workflows/gitflow-workflow) — Atlassian's GitFlow guide

---

**Previous:** [7.5 Release Management](05-release-management.md) | **Next:** [Module 08 — Advanced Practices](../08-advanced-and-team-practices/01-stash.md)

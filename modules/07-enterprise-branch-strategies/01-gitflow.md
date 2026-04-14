# Lesson 7.1: GitFlow

## Learning Objectives

By the end of this lesson you will be able to:
- Describe all five branch roles in GitFlow
- Execute the complete feature → release → main lifecycle
- Execute the hotfix lifecycle
- Explain when GitFlow is and isn't appropriate

---

## Prerequisites

- **Completed:** Module 06 — Reverting and Recovery

---

## 1.1 What Is GitFlow?

GitFlow is a branching model designed by Vincent Driessen (2010) for software with scheduled releases, versioning, and long-term maintenance branches. It defines strict rules for how branches are created, used, and merged.

### Branch Roles

| Branch | Lifetime | Purpose |
|--------|----------|---------|
| `main` | Permanent | Production-ready code only. Every commit is a release. |
| `develop` | Permanent | Integration branch. Features merge here. |
| `feature/*` | Temporary | New features — cut from `develop`, merged back to `develop` |
| `release/*` | Temporary | Release preparation — cut from `develop`, merged to `main` AND `develop` |
| `hotfix/*` | Temporary | Emergency production fixes — cut from `main`, merged to `main` AND `develop` |

> **Key concept:** In GitFlow, `main` is always production-ready. No direct commits to `main` — every change enters through a controlled merge from `release/*` or `hotfix/*`. The `develop` branch accumulates features until a release is cut.

---

## 1.2 Feature Development

```bash
git switch develop
git switch -c feature/user-auth

# Work, commit...
git add .
git commit -m "feat: add user authentication"

# Finish the feature — merge back to develop
git switch develop
git merge --no-ff feature/user-auth -m "feat: merge user-auth feature"
git branch -d feature/user-auth
git push origin develop
```

---

## 1.3 Release Preparation

When `develop` has enough features for a release:

```bash
git switch develop
git switch -c release/1.2.0

# Only bug fixes and release prep allowed — no new features
echo "1.2.0" > VERSION
git add VERSION && git commit -m "chore: bump version to 1.2.0"

echo "if (!user.active) return null;" >> src/auth.js
git add src/auth.js
git commit -m "fix: resolve login edge case found in QA"

# Merge to main and tag
git switch main
git merge --no-ff release/1.2.0 -m "chore: release version 1.2.0"
git tag -a v1.2.0 -m "Release version 1.2.0"

# CRITICAL: merge release back to develop (includes the bug fixes)
git switch develop
git merge --no-ff release/1.2.0 -m "chore: merge release/1.2.0 back to develop"

git branch -d release/1.2.0
git push origin main develop --tags
```

---

## 1.4 Hotfix

A critical bug is found in production:

```bash
git switch main                                    # hotfix starts from main (not develop)
git switch -c hotfix/1.2.1

echo "if (!token) throw new Error('invalid token');" >> src/auth.js
git add src/auth.js
git commit -m "fix: critical security vulnerability in auth"
echo "1.2.1" > VERSION && git add VERSION
git commit -m "chore: bump version to 1.2.1"

# Merge to main and tag
git switch main
git merge --no-ff hotfix/1.2.1 -m "chore: hotfix 1.2.1"
git tag -a v1.2.1 -m "Hotfix version 1.2.1"

# CRITICAL: merge back to develop
git switch develop
git merge --no-ff hotfix/1.2.1 -m "chore: merge hotfix/1.2.1 to develop"

git branch -d hotfix/1.2.1
git push origin main develop --tags
```

> **Key concept:** Forgetting to merge a hotfix back to `develop` means the fix will be absent from the next release. Always merge hotfixes to BOTH `main` AND `develop`.

**Try it:**
```bash
bash modules/07-enterprise-branch-strategies/exercises/setup.sh
cd ~/git-training-sandbox/ex07
git log --oneline --graph --all --decorate    # see the starting state
```

---

## 1.5 GitFlow Summary Diagram

```
main:     ---o-----------o-----------o
              |           |           |
              |           hotfix/1.0.1 |
develop:  --*-+-*-*-*-*-*-+-*-*-*-*--+---
              |           |           |
              feature/A   |           release/1.1
```

---

## 1.6 When to Use GitFlow

**Use GitFlow when:**
- Desktop applications, mobile apps (app store release cycles)
- APIs with versioned endpoints that must be maintained simultaneously
- Enterprise software with compliance-driven release gates
- Products where customers run specific versions (not always the latest)

**Avoid GitFlow when:**
- Building SaaS products with continuous deployment
- Your team deploys multiple times per day
- You have fewer than 10 developers
- You find yourself maintaining many long-lived branches

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| 5 branch roles | `main`, `develop`, `feature/*`, `release/*`, `hotfix/*` |
| `develop` is the integration branch | Features merge to `develop`, not `main` |
| Release branch | Freezes develop for testing; bug fixes only; merges to BOTH `main` and `develop` |
| Hotfix rule | Always merge to BOTH `main` AND `develop` |

---

## Further Reading

- [A successful Git branching model](https://nvie.com/posts/a-successful-git-branching-model/) — the original GitFlow article by Vincent Driessen
- [GitFlow cheat sheet](https://danielkummer.github.io/git-flow-cheatsheet/) — visual reference

---

**Previous:** [Module 06](../06-reverting-and-recovery/04-reflog-recovery.md) | **Next:** [7.2 Trunk-Based Development](02-trunk-based-development.md)

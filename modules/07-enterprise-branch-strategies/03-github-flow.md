# Lesson 7.3: GitHub Flow

## Learning Objectives

By the end of this lesson you will be able to:
- Follow the six rules of GitHub Flow
- Execute the full GitHub Flow lifecycle for a feature
- Choose between squash merge, merge commit, and rebase merge for PRs
- Explain how releases work in GitHub Flow

---

## Prerequisites

- **Completed:** Lesson 7.2 — Trunk-Based Development

---

## 3.1 What Is GitHub Flow?

GitHub Flow is a lightweight, PR-centric branching model. It has one hard rule: `main` must always be deployable. Everything else is a feature branch that gets reviewed via a Pull Request before merging.

### The Six Rules

1. `main` is always deployable
2. All work happens on feature branches cut from `main`
3. Feature branches are pushed early and often
4. Open a Pull Request to start review and discussion
5. Merge only after CI passes and at least one approval
6. Deploy immediately after merging to `main`

---

## 3.2 The GitHub Flow Lifecycle

```bash
# 1. Update main
git switch main
git pull origin main

# 2. Create a feature branch with a descriptive name
git switch -c feature/add-email-notifications

# 3. Commit regularly and push early
git commit -m "feat: add email template engine"
git push -u origin feature/add-email-notifications
# (Open PR as soon as there is something to review — even a draft)

# 4. Address review comments
git commit -m "refactor: use HTML templates per review feedback"
git push origin feature/add-email-notifications

# 5. Merge after approval and green CI
# (squash merge is common)

# 6. Delete the branch
git branch -d feature/add-email-notifications
git push origin --delete feature/add-email-notifications

# 7. Deploy from main (often automatic in CI/CD)
```

---

## 3.3 The Pull Request as a Gate

The PR serves as:
- A code review mechanism (automated + peer)
- A discussion thread for design decisions
- A CI/CD gate — no merge without green tests
- A permanent record of what was changed and why

> **Key concept:** In GitHub Flow, the PR is mandatory — not optional. Every change to `main` goes through review. This discipline is what allows `main` to remain always deployable.

---

## 3.4 Merge Strategies for PRs

GitHub/GitLab offers three options when merging a PR:

| Option | History |
|--------|---------|
| **Merge commit** | Merge commit in `main`; full branch history visible |
| **Squash and merge** | Single commit in `main`; branch history collapsed |
| **Rebase and merge** | Commits replayed linearly in `main`; no merge commit |

Most teams using GitHub Flow prefer **Squash and merge** for a clean `main` history, or **Rebase and merge** when individual commit granularity matters.

---

## 3.5 Releases in GitHub Flow

Since `main` is always deployable, a release is just a tag:

```bash
git tag -a v1.5.0 -m "Release 1.5.0"
git push origin v1.5.0
```

Many teams automate this with `semantic-release` or `release-please` — triggered by CI when a commit matching the release pattern lands on `main`.

---

## 3.6 When to Use GitHub Flow

**Use GitHub Flow when:**
- SaaS web applications that deploy continuously
- Teams using GitHub, GitLab, or Bitbucket for code review
- Small to medium teams (2–50 developers)
- GitFlow feels like overkill

**Limitations:**
- Does not natively support multiple maintained versions
- `main` must always be deployable — requires disciplined CI/CD
- PR review latency can slow deployment frequency

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| `main` is always deployable | The single enforced rule of GitHub Flow |
| PR is mandatory | All changes go through review — no direct commits to `main` |
| Squash merge | One commit per feature on `main` — clean and revertable |
| Release = tag on main | No release branches needed |

---

## Further Reading

- [GitHub Flow](https://docs.github.com/en/get-started/using-github/github-flow) — official documentation
- [GitHub CLI](https://cli.github.com/) — `gh pr create`, `gh pr merge` etc.

---

**Previous:** [7.2 Trunk-Based Development](02-trunk-based-development.md) | **Next:** [7.4 Strategy Comparison](04-strategy-comparison.md)

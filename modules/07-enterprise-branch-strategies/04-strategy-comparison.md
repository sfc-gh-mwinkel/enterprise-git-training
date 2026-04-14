# Lesson 7.4: Strategy Comparison

## Learning Objectives

By the end of this lesson you will be able to:
- Compare GitFlow, GitHub Flow, and TBD across key dimensions
- Use a decision framework to choose a strategy for a given team
- Identify common anti-patterns and their solutions
- Understand hybrid models used in practice

---

## Prerequisites

- **Completed:** Lessons 7.1–7.3

---

## 4.1 Side-by-Side Comparison

| Dimension | GitFlow | GitHub Flow | Trunk-Based Dev |
|---|---|---|---|
| Permanent branches | `main` + `develop` | `main` only | `main` only |
| Feature branch lifetime | Days to weeks | Days | Hours to 2 days |
| Code review mechanism | PR before merging to `develop` | PR to `main` | PR to `main` (same day) |
| Release mechanism | `release/*` branches | Tag on `main` | Tag on `main` |
| Hotfix mechanism | `hotfix/*` from `main` | Branch from `main`, deploy | Branch from `main`, deploy |
| Merge frequency | Low | Medium | High (daily or more) |
| Merge conflicts | Often large | Medium | Rare (small diffs) |
| CI/CD requirement | Optional | Recommended | Required |
| Multiple versions supported | Yes | Limited | No |
| Learning curve | High | Low | Medium (feature flags) |

---

## 4.2 Decision Framework

```
Do you maintain multiple released versions simultaneously?
├── YES → GitFlow (or a GitFlow variant)
└── NO
    └── Do you deploy continuously (daily or faster)?
        ├── YES → Trunk-Based Development
        └── NO → GitHub Flow
```

---

## 4.3 Common Anti-Patterns

| Anti-Pattern | Problem | Solution |
|---|---|---|
| Feature branches lasting 3+ weeks | Massive merge conflicts at integration | Enforce shorter branches; use feature flags |
| Committing directly to `main` | Bypasses review; risks broken builds | Protect `main` (require PRs) |
| Not updating feature branches with `develop`/`main` | Features diverge from shared state | Pull/rebase daily |
| Hotfixes applied only to `main` | Bug reappears after next release | Always merge hotfix to BOTH `main` AND `develop` |
| Hundreds of stale branches | Confusion and clutter | Delete branches after merging; audit monthly |

---

## 4.4 Hybrid Models

Real-world teams often adapt these models:

### Scaled GitFlow

GitFlow structure with shorter feature branches (1–3 days) and automated CI/CD on every push. Retains the release branch stabilization period.

### GitHub Flow + Release Branches

Feature branches merge to `main` (GitHub Flow style). Short-lived `release/*` branches are cut for stabilization before deployment.

### GitLab Flow

Feature branches → `main` (GitHub Flow-style review). Environment branches: `main` → `staging` → `production`. Deployment is controlled by which environment branch is updated.

---

## 4.5 Branch Protection Rules

Regardless of strategy, protect your integration branches:

```
main:
  - Require pull request reviews (1-2 required approvers)
  - Require status checks to pass (CI/CD)
  - Require branches to be up to date before merging
  - Restrict direct pushes

develop (GitFlow):
  - Require status checks
  - Allow direct push only from release/* and hotfix/*
```

These rules are configured in GitHub/GitLab/Bitbucket repository settings — not in git itself.

---

## 4.6 Migration Paths

### GitFlow → GitHub Flow

1. Merge `develop` into `main` (clean slate)
2. Establish PR-to-main workflow
3. Update CI/CD to deploy from `main` automatically
4. Delete `develop` branch (or retire it)

### GitHub Flow → TBD

1. Establish feature flag infrastructure
2. Set a 2-day maximum branch lifetime policy
3. Ensure CI/CD pipeline runs in under 10 minutes
4. Gradually reduce branch lifetimes over 2–3 sprints

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Multiple maintained versions | → GitFlow |
| Continuous deployment | → TBD |
| PR-centric, simple model | → GitHub Flow |
| Key protection | Protect `main` with PR requirements and status checks regardless of strategy |

---

## Further Reading

- [Comparing workflows](https://www.atlassian.com/git/tutorials/comparing-workflows) — Atlassian's comparison
- [GitLab Flow](https://about.gitlab.com/topics/version-control/what-is-gitlab-flow/) — the environment-branch hybrid

---

**Previous:** [7.3 GitHub Flow](03-github-flow.md) | **Next:** [7.5 Release Management](05-release-management.md)

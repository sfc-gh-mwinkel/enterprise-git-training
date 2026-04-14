# Lesson 7.2: Trunk-Based Development

## Learning Objectives

By the end of this lesson you will be able to:
- Explain the core principles of Trunk-Based Development
- Describe how feature flags enable continuous integration
- Execute the typical TBD developer workflow
- Identify the CI/CD requirements TBD demands

---

## Prerequisites

- **Completed:** Lesson 7.1 — GitFlow

---

## 2.1 What Is Trunk-Based Development?

Trunk-Based Development (TBD) is a branching model where all developers commit to a single shared branch (the "trunk," usually `main`) as frequently as possible — ideally at least once per day. Feature branches are extremely short-lived (hours to 2 days), and incomplete features are hidden behind **feature flags** rather than kept in long-lived branches.

### Core Principles

1. **One shared integration branch** — `main`
2. **Short-lived feature branches** — under 2 days, often merged same day
3. **Feature flags** for incomplete features — code merges before it is "live"
4. **Continuous integration** — every commit is built and tested automatically
5. **Everyone works close to HEAD** — no divergent streams

```
main:  ---o---o---o---o---o---o---o---o---
             /\   /\   /\
          f1  f2  f3  f4   (all short-lived)
```

> **Key concept:** Feature flags (environment variables, config values, or code gates) allow merging incomplete features without exposing them to users. The code is integrated continuously, but the feature is only "turned on" when complete.

---

## 2.2 Typical TBD Developer Flow

```bash
# 1. Always start from latest main
git switch main
git pull --rebase origin main

# 2. Create a short-lived branch
git switch -c feature/add-rate-limiting

# 3. Small, focused commits
git commit -m "feat: add rate limit middleware (behind flag)"
git commit -m "test: add rate limiting tests"

# 4. Rebase before merging (stay current with main)
git fetch origin
git rebase origin/main

# 5. Push and create PR
git push -u origin feature/add-rate-limiting
# PR merged within hours via CI green + review

# 6. Delete branch
git branch -d feature/add-rate-limiting
```

---

## 2.3 Feature Flags

```javascript
const featureFlags = {
  rateLimiting: process.env.FEATURE_RATE_LIMITING === 'true',
  newPaymentFlow: process.env.FEATURE_NEW_PAYMENT === 'true',
};

if (featureFlags.rateLimiting) {
  app.use(rateLimitMiddleware());
}
```

Benefits:
- Code is integrated continuously (no merge hell from long-lived branches)
- Features can be enabled per-environment (staging but not production)
- Features can be rolled back without reverting git commits — just toggle the flag

---

## 2.4 Releases in TBD

Releases in TBD are tags on `main`:

```bash
git tag -a v2.3.0 -m "Release 2.3.0"
git push origin --tags
```

Some teams cut short-lived release branches for critical fixes:
```bash
git switch -c release/2.3 main
git cherry-pick <critical-fix-hash>
git tag -a v2.3.1 -m "Release 2.3.1"
```

---

## 2.5 CI/CD Requirements

TBD requires mature CI/CD infrastructure:
- Every push to any branch triggers a full test suite
- Broken builds must be fixed within minutes
- Automated deployment from `main` to staging (and often production)
- Fast test suites (under 10 minutes is the goal)

---

## 2.6 When to Use TBD

**Use TBD when:**
- SaaS products with continuous deployment
- Teams with mature CI/CD pipelines
- You are experiencing pain from long-lived branches and big merges
- Google, Meta, and most modern tech companies at scale

**Avoid TBD when:**
- You have no feature flag infrastructure
- Your CI/CD pipeline is slow or unreliable
- Your team has external release obligations or compliance requirements

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| One trunk | All work integrates to `main` at least daily |
| Short branches | Under 2 days; no long-running parallel streams |
| Feature flags | Merge incomplete features without exposing them to users |
| CI/CD requirement | TBD only works with fast, reliable automated testing |

---

## Further Reading

- [Trunk Based Development](https://trunkbaseddevelopment.com/) — comprehensive TBD reference
- [Feature Flags](https://martinfowler.com/articles/feature-toggles.html) — Martin Fowler's guide

---

**Previous:** [7.1 GitFlow](01-gitflow.md) | **Next:** [7.3 GitHub Flow](03-github-flow.md)

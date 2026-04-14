# Module 07 — Enterprise Branch Strategies

**Estimated time:** 2-3 hours
**Prerequisites:** Module 06

---

## What You Will Learn

- The complete GitFlow model: when, why, and how
- Trunk-Based Development (TBD): CI/CD-native branching
- GitHub Flow: the PR-centric, deploy-frequently model
- How to compare strategies and choose one for your team
- Release management: tagging, versioning, hotfixes
- The hotfix workflow across all three strategies

---

## Lessons

1. [GitFlow](01-gitflow.md)
2. [Trunk-Based Development](02-trunk-based-development.md)
3. [GitHub Flow](03-github-flow.md)
4. [Strategy Comparison](04-strategy-comparison.md)
5. [Release Management](05-release-management.md)
6. [Hotfix Workflow](06-hotfix-workflow.md)

---

## Exercise

[Exercise README](exercises/README.md)

**Setup:**
```bash
bash modules/07-enterprise-branch-strategies/exercises/setup.sh
```

---

## The Three Models at a Glance

| Model | Branch Complexity | Release Cadence | Best For |
|-------|------------------|-----------------|----------|
| GitFlow | High | Scheduled / versioned | Products with multiple concurrent versions |
| GitHub Flow | Low | Continuous (every PR) | SaaS products, rapid iteration |
| Trunk-Based Dev | Very Low | Continuous | High-velocity CI/CD teams |

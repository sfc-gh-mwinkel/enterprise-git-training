# Module 03 — Merging

**Estimated time:** 1.5-2 hours
**Prerequisites:** Module 02

---

## What You Will Learn

- The two fundamental merge types: fast-forward and three-way
- How to recognize and resolve merge conflicts
- The four merge strategy flags and when to use each
- How merge decisions affect long-term history readability

---

## Lessons

1. [Fast-Forward Merge](01-fast-forward-merge.md)
2. [Three-Way Merge](02-three-way-merge.md)
3. [Merge Conflicts](03-merge-conflicts.md)
4. [Merge Strategies](04-merge-strategies.md)

---

## Exercise

[Exercise README](exercises/README.md)

**Setup:**
```bash
bash modules/03-merging/exercises/setup.sh
```

---

## Key Concepts

### Merge Strategies at a Glance

| Flag | Creates Merge Commit | History |
|------|---------------------|---------|
| (default, FF possible) | No | Linear |
| `--no-ff` | Always | Preserves branch structure |
| `--squash` | No (manual commit needed) | Single squashed commit |
| `--ff-only` | Fails if not possible | Always linear or error |

Choosing a merge strategy is a team policy decision. Consistency matters more than which option you pick.

# Module 05 — Cherry Picking

**Estimated time:** 1 hour
**Prerequisites:** Module 04

---

## What You Will Learn

- How `git cherry-pick` works (it applies a commit's diff, not the commit itself)
- Cherry-picking single commits and ranges
- Resolving conflicts during a cherry-pick
- When cherry-pick is the right tool — and when it isn't

---

## Lessons

1. [Basic Cherry Pick](01-basic-cherry-pick.md)
2. [Cherry Pick Ranges](02-cherry-pick-range.md)
3. [Cherry Pick Conflicts](03-cherry-pick-conflicts.md)
4. [When to Cherry Pick](04-when-to-cherry-pick.md)

---

## Exercise

[Exercise README](exercises/README.md)

**Setup:**
```bash
bash modules/05-cherry-picking/exercises/setup.sh
```

---

## Key Concept

Cherry-pick creates a **new commit** with a **new hash** — it does not move the original commit. If you cherry-pick a fix from `main` to `release/1.x`, both branches now have commits with the same changes but different hashes. This is intentional and normal.

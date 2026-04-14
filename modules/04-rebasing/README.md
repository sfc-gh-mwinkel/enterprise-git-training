# Module 04 — Rebasing

**Estimated time:** 2-3 hours
**Prerequisites:** Module 03

---

## What You Will Learn

- How rebase works internally (replaying commits)
- Interactive rebase: squash, fixup, edit, reorder, drop
- The critical rule about rebasing shared history
- When to choose rebase over merge
- The `--onto` flag for surgical branch relocation

---

## Lessons

1. [Basic Rebase](01-basic-rebase.md)
2. [Interactive Rebase](02-interactive-rebase.md)
3. [Rebase vs Merge](03-rebase-vs-merge.md)
4. [Rebase --onto](04-rebase-onto.md)

---

## Exercise

[Exercise README](exercises/README.md)

**Setup:**
```bash
bash modules/04-rebasing/exercises/setup.sh
```

---

## The Golden Rule of Rebasing

**Never rebase commits that have been pushed to a shared branch.**

Rebasing rewrites commit hashes. If someone else has based work on those commits, their history will diverge from yours in an unrecoverable way. Only rebase:
- Local commits not yet pushed
- Commits on your personal feature branch (and you use `--force-with-lease` to push)

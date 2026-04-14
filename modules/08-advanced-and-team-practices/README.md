# Module 08 — Advanced and Team Practices

**Estimated time:** 2-3 hours
**Prerequisites:** Module 07

---

## What You Will Learn

- `git stash`: safely set aside work in progress
- Annotated tags, semantic versioning conventions, and release automation
- Submodules: managing repositories within repositories
- Git hooks: automating quality gates at commit and push time
- `git bisect`: binary search to identify the commit that introduced a regression
- `git worktree`: maintain multiple working directories from a single repository

---

## Lessons

1. [Stash](01-stash.md)
2. [Tags and Releases](02-tags-and-releases.md)
3. [Submodules](03-submodules.md)
4. [Git Hooks](04-git-hooks.md)
5. [Bisect](05-bisect.md)
6. [Worktrees](06-worktrees.md)

---

## Exercise

[Exercise README](exercises/README.md)

**Setup:**
```bash
bash modules/08-advanced-and-team-practices/exercises/setup.sh
```

The exercise focuses on `git bisect` with an automated test script to find a regression.

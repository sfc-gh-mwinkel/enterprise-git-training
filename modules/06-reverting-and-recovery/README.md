# Module 06 — Reverting and Recovery

**Estimated time:** 1.5-2 hours
**Prerequisites:** Module 05

---

## What You Will Learn

- The difference between safe and destructive history operations
- `git revert`: creating a new commit that undoes previous work (safe on shared branches)
- `git reset`: moving HEAD (and optionally the index/working tree) backward
- `git restore`: targeted file-level operations
- `git reflog`: your safety net for recovering "lost" commits

---

## Lessons

1. [git revert](01-git-revert.md) — Safe undo: new commit, history preserved
2. [git reset](02-git-reset.md) — Move HEAD: --soft, --mixed, --hard
3. [git restore](03-git-restore.md) — File-level discard and unstage
4. [Reflog Recovery](04-reflog-recovery.md) — Finding lost commits

---

## Exercise

[Exercise README](exercises/README.md)

**Setup:**
```bash
bash modules/06-reverting-and-recovery/exercises/setup.sh
```

---

## Safety Matrix

| Command | Safe on shared branches? | Rewrites history? | Recovery method |
|---------|--------------------------|-------------------|-----------------|
| `git revert` | Yes | No | Revert the revert |
| `git reset --soft` | No (rewrites) | Yes | reflog |
| `git reset --mixed` | No | Yes | reflog |
| `git reset --hard` | No | Yes | reflog |
| `git restore` | Yes | No (unstaged only) | re-edit file |

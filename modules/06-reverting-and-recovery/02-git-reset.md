# Lesson 6.2: git reset

## Learning Objectives

By the end of this lesson you will be able to:
- Distinguish between `--soft`, `--mixed`, and `--hard` reset modes
- Use reset to undo local commits, combine commits, and fix staging mistakes
- Understand which areas of git each mode affects
- Know when reset is safe vs dangerous

---

## Prerequisites

- **Completed:** Lesson 6.1 — git revert

---

## 2.1 What Is `git reset`?

`git reset` moves the branch pointer (HEAD) backward to a previous commit. Unlike `git revert`, it rewrites history — the commits you reset past are no longer on the branch. This makes it powerful for local cleanup and dangerous on shared branches.

The three modes control how much of the state is reset:

| Mode | Branch Pointer | Staging Area | Working Tree |
|------|---------------|--------------|--------------|
| `--soft` | Moved to target | Unchanged (changes staged) | Unchanged |
| `--mixed` (default) | Moved to target | Reset to target | Unchanged |
| `--hard` | Moved to target | Reset to target | Reset to target |

---

## 2.2 `--soft` — Uncommit but Keep Staged

```bash
git reset --soft HEAD~1     # undo last commit; changes are staged and ready to re-commit
git reset --soft HEAD~3     # undo last 3 commits; all changes staged
```

Use this to:
- Combine multiple commits into one (`reset --soft HEAD~3`, then `git commit`)
- Fix a commit that had the wrong message (reset, re-stage, re-commit)

> **Key concept:** `--soft` is the safest reset mode. Your work is not lost — it is just uncommitted. You can re-commit it differently.

**Try it:**
```bash
cd ~/git-training-sandbox/ex06
git log --oneline -4
git reset --soft HEAD~2       # uncommit last 2 commits
git status                    # both sets of changes are staged
git commit -m "feat: combine the two previous changes"
git log --oneline -4
```

---

## 2.3 `--mixed` — Uncommit and Unstage

```bash
git reset HEAD~1              # undo last commit; changes in working tree, unstaged
git reset HEAD~1 src/auth.js  # reset a specific file to HEAD~1
```

Use this to:
- Redo the staging strategy for a commit (e.g., split it differently)
- Unstage specific files: `git reset HEAD src/auth.js` (equivalent to `git restore --staged`)

---

## 2.4 `--hard` — Uncommit and Discard

```bash
git reset --hard HEAD~1       # undo last commit AND discard all its changes
git reset --hard HEAD~3       # undo last 3 commits AND discard changes
git reset --hard origin/main  # reset local branch to match origin/main exactly
```

Use this to:
- Completely discard a failed experiment
- Reset a local branch to the remote state after a bad merge

> **Key concept:** `--hard` is destructive. The changes are gone from your working tree — there is no undo (unless they were committed, in which case `git reflog` can recover them). Never use `--hard` on a shared branch.

---

## 2.5 Resetting Specific Files

`git reset` with a file path only modifies the staging area (equivalent to `--mixed` for that file):

```bash
git reset HEAD src/auth.js     # unstage src/auth.js (keep working tree)
# same as:
git restore --staged src/auth.js
```

---

## 2.6 Safety Summary

| Command | Safe on shared branches? |
|---------|--------------------------|
| `git reset --soft` | No — rewrites history visible to others |
| `git reset --mixed` | No — rewrites history |
| `git reset --hard` | No — rewrites history AND destroys changes |
| `git revert` | YES — creates a new commit, history preserved |

Never reset commits that have been pushed. If you must undo pushed work, use `git revert`.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| `--soft` | Move HEAD back; changes stay staged — safe for local re-committing |
| `--mixed` | Move HEAD back; changes stay in working tree but unstaged |
| `--hard` | Move HEAD back AND discard changes — destructive |
| Reset vs revert | Reset rewrites history (local only); revert adds a new commit (safe for shared) |

---

## Further Reading

- [git reset](https://git-scm.com/docs/git-reset) — full reference
- [Reset Demystified](https://git-scm.com/book/en/v2/Git-Tools-Reset-Demystified) — the definitive explanation of the three modes

---

**Previous:** [6.1 git revert](01-git-revert.md) | **Next:** [6.3 git restore](03-git-restore.md)

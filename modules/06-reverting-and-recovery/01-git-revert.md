# Lesson 6.1: git revert

## Learning Objectives

By the end of this lesson you will be able to:
- Explain why `git revert` is safe on shared branches while `git reset` is not
- Revert a single commit, a range of commits, and a merge commit
- Use `--no-commit` to combine multiple reverts into one commit
- Understand the "revert the revert" pattern

---

## Prerequisites

- **Completed:** Module 05 — Cherry Picking
- Sandbox initialized (`bash scripts/init-training.sh`)

---

## 1.1 What Is `git revert`?

`git revert` creates a **new commit** that applies the inverse of a previous commit's changes. The original commit stays in history. This is the safe way to undo changes that have already been pushed to a shared branch.

```
Before:  A -- B -- C(bad) -- D
After:   A -- B -- C(bad) -- D -- R (revert of C, inverse changes)
```

The content after `R` is as if `C` never happened, but the history shows both `C` and `R`. Anyone who pulls gets both.

> **Key concept:** `git revert` is the only way to undo changes on a shared branch without rewriting history. It preserves the full audit trail — the original commit is still visible, and so is the intentional reversion.

---

## 1.2 Basic Usage

```bash
git revert <commit-hash>              # create a revert commit (opens editor for message)
git revert <commit-hash> --no-edit    # use the default "Revert '...'" message
git revert HEAD                       # revert the last commit
git revert HEAD~3                     # revert the commit 3 steps ago
```

---

## 1.3 Reverting a Range

```bash
git revert HEAD~3..HEAD               # revert last 3 commits (creates 3 separate revert commits)
git revert --no-commit HEAD~3..HEAD   # stage all reverts, then commit once
git commit -m "revert: remove broken payment module"
```

Using `--no-commit` (or `-n`) is cleaner when reverting multiple commits — you produce a single meaningful commit instead of three "Revert '...'" commits.

**Try it:**
```bash
cd ~/git-training-sandbox/ex06   # run setup.sh first
git log --oneline

git revert --no-commit HEAD~2..HEAD    # revert last 2 commits into staging
git diff --staged                       # review what the revert will change
git commit -m "revert: undo last two changes"
git log --oneline
```

---

## 1.4 Checking the Revert Before Committing

```bash
git revert --no-commit HEAD
git diff --staged                    # see what the revert will change
git revert --abort                   # cancel the staged revert
# OR
git commit -m "revert: ..."         # commit it
```

---

## 1.5 Reverting a Merge Commit

Merge commits have two parents. You must tell git which parent to treat as the "mainline":

```bash
git revert -m 1 <merge-commit-hash>   # revert, keeping parent 1 (usually main)
git revert -m 2 <merge-commit-hash>   # revert, keeping parent 2 (the feature tip)
```

`-m 1` is the most common — it undoes the merge and returns `main` to the state before the feature was merged.

> **Key concept:** After reverting a merge commit, re-merging the same branch later is tricky — git thinks the branch's commits are already present. You must first revert the revert commit before merging again.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| `git revert` | Creates a new commit that undoes a previous commit — safe on shared branches |
| `--no-commit` | Stage all reverts first, commit once |
| `git revert HEAD` | Undo the last commit (new inverse commit) |
| `-m 1` | Required when reverting a merge commit |
| Revert of a revert | Restores the original changes — valid and useful |

---

## Further Reading

- [git revert](https://git-scm.com/docs/git-revert) — full reference
- [Undoing Things](https://git-scm.com/book/en/v2/Git-Basics-Undoing-Things) — revert vs reset explained

---

**Previous:** [Module 05](../05-cherry-picking/04-when-to-cherry-pick.md) | **Next:** [6.2 git reset](02-git-reset.md)

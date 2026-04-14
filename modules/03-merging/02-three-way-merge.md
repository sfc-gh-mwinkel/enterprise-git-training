# Lesson 3.2: Three-Way Merge

## Learning Objectives

By the end of this lesson you will be able to:
- Explain how a three-way merge works and what a merge commit represents
- Perform a three-way merge with `--no-ff`
- Understand the merge base and why it matters
- Abort a merge at any point

---

## Prerequisites

- **Completed:** Lesson 3.1 — Fast-Forward Merge

---

## 2.1 What Is a Three-Way Merge?

When two branches have diverged, git must create a **merge commit** — a commit with two parents. To determine what the result should look like, git uses three snapshots:

1. The **merge base** — the most recent common ancestor of the two branches
2. The tip of the **current branch** (HEAD)
3. The tip of the **incoming branch**

```
main:     A -- B -- X
              \
feature:       C -- D

Merge base: B
Three inputs to the merge algorithm:
  - B (common ancestor)
  - X (current HEAD on main)
  - D (tip of feature)
```

Git applies changes from both branches relative to B. If both branches changed the same lines, a conflict occurs (covered in Lesson 3.3).

> **Key concept:** A merge commit is a record that two independent lines of work were intentionally combined. It has two parents — preserving both histories exactly as they happened.

---

## 2.2 Performing a Three-Way Merge

```bash
git switch main
git merge feature/payments
```

Git opens your editor with a pre-filled merge commit message. Accept or modify it, then save and close.

Verify the result:
```bash
git log --oneline --graph --all --decorate
```

You will see a commit with two parents — the merge commit — connecting the two branch lines.

---

## 2.3 `--no-ff` — Always Create a Merge Commit

By default, git fast-forwards when possible. Use `--no-ff` to force a merge commit even when fast-forward would have worked:

```bash
git merge --no-ff feature/auth -m "feat: merge auth feature"
```

This produces:
```
main:    A -- B -- M
              \   /
feature:       C - D
```

Where `M` is the merge commit with a message you control.

**Why use `--no-ff`?**
- The merge commit groups all commits from the feature branch under a single visible event
- `git revert -m 1 <merge-hash>` can undo the entire feature in one command
- GitFlow requires `--no-ff` for all integration merges

> **Key concept:** `--no-ff` trades a slightly noisier graph for explicit feature grouping. Many enterprise teams mandate it for feature-to-develop and release-to-main merges.

**Try it:**
```bash
cd ~/git-training-sandbox/sandbox-workspace

git switch -c feature/noff-demo
echo "// feature" >> src/app.js
git add src/app.js && git commit -m "feat: no-ff demo commit"

git switch main
git merge --no-ff feature/noff-demo -m "feat: merge no-ff demo"
git log --oneline --graph --all --decorate    # see the merge commit with two parents
git branch -d feature/noff-demo
```

---

## 2.4 Finding the Merge Base

```bash
git merge-base main feature/auth       # prints the SHA of the common ancestor
git merge-base --all main feature/auth # all merge bases (for complex histories)
```

---

## 2.5 Aborting a Merge

If you started a merge and want to cancel (even mid-conflict):

```bash
git merge --abort
```

This is safe at any point before you complete the merge. It restores your working tree and staging area to the pre-merge state.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Three-way merge | Uses merge base + two branch tips to compute the result |
| Merge commit | A commit with two parents recording that two histories were combined |
| `--no-ff` | Force a merge commit even when fast-forward is possible |
| `git merge --abort` | Cancel a merge at any point |
| `git merge-base` | Find the common ancestor of two branches |

---

## Further Reading

- [Basic Merge Conflicts](https://git-scm.com/book/en/v2/Git-Branching-Basic-Branching-and-Merging#_basic_merge_conflicts) — three-way merge in depth
- [git merge](https://git-scm.com/docs/git-merge) — merge reference

---

**Previous:** [3.1 Fast-Forward Merge](01-fast-forward-merge.md) | **Next:** [3.3 Merge Conflicts](03-merge-conflicts.md)

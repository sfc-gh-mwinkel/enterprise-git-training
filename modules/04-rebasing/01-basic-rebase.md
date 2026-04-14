# Lesson 4.1: Basic Rebase

## Learning Objectives

By the end of this lesson you will be able to:
- Explain what rebasing does to commit history
- Rebase a feature branch onto main to keep it current
- Resolve conflicts that arise during a rebase
- Understand why rebased commits have new hashes
- Force push safely after rebasing a pushed branch

---

## Prerequisites

- **Completed:** Module 03 — Merging
- Sandbox initialized (`bash scripts/init-training.sh`)

---

## 1.1 What Is Rebasing?

Rebasing takes your commits and **replays** them on top of a different base. Unlike merge, no merge commit is created — the result looks like you branched from the new base all along.

```
Before rebase:
main:    A -- B -- C
              \
feature:       D -- E

After git rebase main (from feature):
main:    A -- B -- C
                    \
feature:             D' -- E'
```

`D'` and `E'` are **new commits** — same changes as `D` and `E`, but different hashes because their parent changed. The original `D` and `E` still exist (in the reflog) but the branch pointer now points to the new ones.

> **Key concept:** Rebasing rewrites history. The commits on a rebased branch are new objects with new SHA hashes. This is safe on local or personal branches — but dangerous on branches shared with others, because their copies still have the old hashes.

---

## 1.2 Running a Rebase

```bash
git switch feature/auth
git rebase main              # replay feature/auth commits on top of main
```

Or as a one-liner from any branch:
```bash
git rebase main feature/auth
```

**Try it:**
```bash
cd ~/git-training-sandbox/sandbox-workspace
git log --oneline --graph --all    # note the current state

git switch feature/auth
git rebase main

git log --oneline --graph --all    # feature/auth now extends from main's tip
```

---

## 1.3 Rebase Conflicts

Rebase applies commits one at a time. If a commit conflicts with the new base, the process stops at that commit:

```bash
git rebase main
# CONFLICT (content): Merge conflict in src/auth.js
# error: could not apply d1e5c9a... feat: add auth module
```

Resolution steps:

```bash
# 1. Edit the conflicted file to resolve it
# 2. Stage the resolution (do NOT run git commit)
git add src/auth.js

# 3. Continue replaying the remaining commits
git rebase --continue
```

> **Key concept:** During rebase, use `git rebase --continue` — NOT `git commit`. Rebasing is managing commits for you. Committing manually would create an extra, unwanted commit.

To abandon the rebase entirely:
```bash
git rebase --abort      # restore to pre-rebase state
```

---

## 1.4 Keeping a Feature Branch Current

Many teams prefer rebasing over merging when syncing a feature branch with main:

```bash
git fetch origin
git rebase origin/main     # keeps your feature branch current without merge commits
```

This produces a clean linear history. Compare:

| `git merge origin/main` | `git rebase origin/main` |
|-------------------------|--------------------------|
| Creates a merge commit every time | No merge commits |
| Branch history shows when you synced | Branch history stays focused on the feature |
| Easier to see integration points | Cleaner, easier to read |

---

## 1.5 Force Push After Rebasing

If you have already pushed the branch, a rebase will require a force push (the hashes changed):

```bash
git push --force-with-lease origin feature/auth
```

> **Key concept:** Always use `--force-with-lease` instead of `--force`. `--force-with-lease` checks that no one else has pushed to the branch since your last fetch — if they have, it refuses to push and protects their work. `--force` overwrites without checking.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Rebase = replay | Your commits are applied one-by-one onto the new base |
| New hashes | Rebased commits are new objects — hashes change |
| `git rebase --continue` | Resume after resolving a conflict (not `git commit`) |
| `git rebase --abort` | Cancel the rebase and restore pre-rebase state |
| `--force-with-lease` | Safe force push after rebasing a pushed branch |

---

## Further Reading

- [Rebasing](https://git-scm.com/book/en/v2/Git-Branching-Rebasing) — complete rebase guide
- [git rebase](https://git-scm.com/docs/git-rebase) — full reference

---

**Previous:** [Module 03](../03-merging/04-merge-strategies.md) | **Next:** [4.2 Interactive Rebase](02-interactive-rebase.md)

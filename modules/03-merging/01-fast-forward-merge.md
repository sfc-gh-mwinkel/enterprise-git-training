# Lesson 3.1: Fast-Forward Merge

## Learning Objectives

By the end of this lesson you will be able to:
- Explain when a fast-forward merge occurs
- Recognize the conditions that prevent fast-forward
- Perform a fast-forward merge and verify the resulting history
- Understand why `--ff-only` is useful in automated pipelines

---

## Prerequisites

- **Completed:** Module 02 — Branching
- Sandbox initialized (`bash scripts/init-training.sh`)

---

## 1.1 What Is a Fast-Forward Merge?

A fast-forward merge occurs when the target branch has not diverged from the branch you are merging in. In other words: the target branch is a direct ancestor of the source branch.

```
Before:
main:     A -- B
                \
feature:         C -- D

After git merge feature (from main):
main:     A -- B -- C -- D
                          ^
                        HEAD (main)
```

There is nothing to "merge" — git simply moves the `main` pointer forward to where `feature` points. No new commit is created. The history is linear.

> **Key concept:** A fast-forward merge does not create a merge commit. The branch history is completely preserved in-line. This is git's default behavior when possible — it keeps history clean and linear.

---

## 1.2 Performing a Fast-Forward Merge

```bash
git switch main
git merge feature/login              # fast-forwards if possible
```

Verify the result:
```bash
git log --oneline --graph --all --decorate
```

The feature branch tip and `main` should now point to the same commit.

**Try it:**
```bash
cd ~/git-training-sandbox/sandbox-workspace

git switch -c feature/ff-demo
echo "// ff demo" >> src/app.js
git add src/app.js && git commit -m "feat: fast-forward demo"

git switch main
git log --oneline --graph --all --decorate    # see diverged branch

git merge feature/ff-demo                     # fast-forward
git log --oneline --graph --all --decorate    # linear history — no merge commit
git branch -d feature/ff-demo
```

---

## 1.3 When Fast-Forward Is Not Possible

If `main` has received commits since `feature` was created, the branches have diverged. Git cannot fast-forward because `main` has history that `feature` does not:

```
main:    A -- B -- X (new commit on main)
              \
feature:       C -- D
```

In this case, git will perform a **three-way merge** instead (covered in Lesson 3.2).

---

## 1.4 Forcing Fast-Forward Only

Use `--ff-only` when you want the merge to fail unless fast-forward is possible. This is common in CI/CD pipelines that require developers to rebase before merging:

```bash
git merge --ff-only feature/login    # fails if branches have diverged
```

If the branches have diverged, you get:
```
fatal: Not possible to fast-forward, aborting.
```

The developer must rebase first, then try again:
```bash
git switch feature/login
git rebase main
git switch main
git merge --ff-only feature/login    # now succeeds
```

> **Key concept:** Teams using `--ff-only` on main require all feature branches to be rebased up to date before merging. This produces a perfectly linear main branch — every commit bisectable, every feature clearly identifiable.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Fast-forward | No merge commit — the target branch pointer simply moves forward |
| Required condition | Target branch must be a direct ancestor of the source branch |
| Default behavior | Git fast-forwards automatically when possible |
| `--ff-only` | Fail loudly if fast-forward is not possible |

---

## Further Reading

- [Basic Merging](https://git-scm.com/book/en/v2/Git-Branching-Basic-Branching-and-Merging) — merge overview including fast-forward
- [git merge](https://git-scm.com/docs/git-merge) — full merge reference

---

**Previous:** [Module 02](../02-branching/03-tracking-branches.md) | **Next:** [3.2 Three-Way Merge](02-three-way-merge.md)

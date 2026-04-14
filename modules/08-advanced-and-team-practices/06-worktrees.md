# Lesson 8.6: Worktrees and Module Exercises

## Learning Objectives

By the end of this lesson you will be able to:
- Create additional worktrees to work on multiple branches simultaneously
- List and remove worktrees
- Apply worktrees to the common "urgent hotfix while mid-feature" scenario
- Complete the Module 08 bisect exercise

---

## Prerequisites

- **Completed:** Lessons 8.1–8.5

---

## 6.1 What Are Worktrees?

`git worktree` lets you check out multiple branches simultaneously in separate directories — all sharing the same `.git/` database. This avoids stashing and context switching when you need to handle urgent work while in the middle of a feature.

| | Multiple Clones | Multiple Worktrees |
|---|---|---|
| `.git/` database | Separate (full copy) | Shared |
| Disk space | Full repo × N | Single repo + small working tree per branch |
| Branch constraint | Independent | Cannot check out the same branch in two worktrees |
| Fetch/push | Per-clone | Shared — fetch once, all worktrees see it |

> **Key concept:** A linked worktree has a `.git` file (not directory) pointing to the main `.git/` directory. They share all objects, refs, and config. Branches checked out in one worktree are locked from being checked out in another.

---

## 6.2 Adding a Worktree

```bash
# Add a worktree for an existing branch
git worktree add ../hotfix-workspace hotfix/1.0.1

# Add a worktree for a new branch
git worktree add -b feature/new-api ../new-api-workspace origin/main

# Add in detached HEAD state (for inspection)
git worktree add --detach ../inspection-workspace abc1234
```

---

## 6.3 Listing Worktrees

```bash
git worktree list
# /home/user/project          abc1234 [main]
# /home/user/hotfix-workspace def5678 [hotfix/1.0.1]
# /home/user/new-api-workspace ghi9012 [feature/new-api]
```

---

## 6.4 Removing a Worktree

```bash
git worktree remove ../hotfix-workspace
# OR
rm -rf ../hotfix-workspace
git worktree prune              # clean up stale worktree references
```

---

## 6.5 Practical Workflow

You're mid-feature, a P1 bug is reported:

```bash
# Add a worktree for the hotfix — no stashing needed
git worktree add -b hotfix/null-payment ../hotfix-work main

cd ../hotfix-work
# Fix the bug, test, commit
git commit -m "fix: validate payment amount"
git push -u origin hotfix/null-payment
# Open PR, get review, merge

# Return to your feature work instantly
cd ../my-project
# Working tree is exactly where you left it
```

---

## 6.6 Limitations

- The same branch cannot be checked out in two worktrees simultaneously
- Hooks still run from the main `.git/hooks/` directory
- Interactive rebase in one worktree can affect another if they share refs

---

## 6.7 Module 08 Exercises

### Setup

```bash
bash modules/08-advanced-and-team-practices/exercises/setup.sh
cd ~/git-training-sandbox/ex08
```

After setup:
- 8 commits on `main`
- The tag `good-start` marks a known-good commit (the `sum()` function works)
- Currently, `sum([1,2,3,4,5])` returns the **wrong answer**
- A test script `test-regression.sh` is ready to use

---

### Task 1 — Verify the Bug

```bash
node -e "const {sum} = require('./src/calc'); console.log(sum([1,2,3,4,5]));"
# Should be 15, but will be wrong

./test-regression.sh
echo "Exit code: $?"    # should be non-zero
```

---

### Task 2 — Start Bisect

```bash
git bisect start
git bisect bad HEAD
git bisect good good-start
# Git tells you how many steps remain and checks out the midpoint
```

---

### Task 3 — Automated Bisect

```bash
git bisect run ./test-regression.sh
```

Watch git check out commits, run the test, and narrow down the range. It ends with:
```
<hash> is the first bad commit
```

---

### Task 4 — Inspect the Culprit

```bash
git show <culprit-hash>
git show <culprit-hash> --stat
```

What change introduced the bug? (Hint: look for a sum initialization change.)

---

### Task 5 — End Bisect and Fix

```bash
git bisect reset       # always reset before fixing
git log --oneline      # back to HEAD
```

Fix the bug:
```bash
# The bug: sum() initializes total to 1 instead of 0
# Edit src/calc.js: change  let total = 1  →  let total = 0
git add src/calc.js
git commit -m "fix: correct sum initialization (was 1, should be 0)"
./test-regression.sh   # should now exit 0
```

---

### Bonus: Stash Practice

While working on the fix, practice the stash workflow:

```bash
echo "// WIP" >> src/calc.js

git stash push -m "WIP: fixing sum initialization"
git log --oneline -3            # inspect without WIP in the way

git stash pop                   # resume
# Complete and commit the fix
```

---

### Success Criteria

- [ ] `git bisect run` identified the exact commit that introduced the bug
- [ ] You can explain what line in that commit caused the regression
- [ ] `./test-regression.sh` exits `0` after your fix
- [ ] `git bisect reset` was run before applying the fix

### Solution

See [`exercises/solution.sh`](exercises/solution.sh) for the scripted equivalent.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Worktrees | Multiple branches checked out simultaneously — no stash required |
| Shared `.git/` | All worktrees share the same objects and refs |
| Branch lock | Cannot check out the same branch in two worktrees |
| `git worktree prune` | Clean up stale references after deleting worktree directories |
| Bisect review | Always inspect the culprit commit with `git show` before fixing |

---

## Further Reading

- [git worktree](https://git-scm.com/docs/git-worktree) — full reference
- [git bisect](https://git-scm.com/docs/git-bisect) — full reference
- [Debugging with Git](https://git-scm.com/book/en/v2/Git-Tools-Debugging-with-Git) — bisect and blame

---

**Previous:** [8.5 Bisect](05-bisect.md) | **You have completed the git training curriculum!**

---

## What's Next?

Now that you've completed all 8 modules, put these skills to work:

1. **Apply the techniques** — pick one topic each week to consciously practice on real work
2. **Review the cheatsheets** — [`commands-reference.md`](../../cheatsheets/commands-reference.md), [`conflict-resolution.md`](../../cheatsheets/conflict-resolution.md), [`branching-strategies.md`](../../cheatsheets/branching-strategies.md)
3. **Run the real-world scenarios** — [`scenarios/`](../../scenarios/) for end-to-end practice

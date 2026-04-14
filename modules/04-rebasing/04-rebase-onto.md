# Lesson 4.4: Rebase --onto and Module Exercises

## Learning Objectives

By the end of this lesson you will be able to:
- Use `git rebase --onto` to move commits to a completely different base
- Disentangle a branch accidentally built on top of another branch
- Move a commit range to a different point in history
- Complete the Module 04 hands-on exercises

---

## Prerequisites

- **Completed:** Lessons 4.1–4.3

---

## 4.1 The Problem `--onto` Solves

Sometimes a branch was accidentally built on the wrong base, or you need to move a chain of commits to a completely different point in history.

**Scenario:** You created `feature/payments` off `feature/auth` (not off `main`). `feature/auth` isn't ready to merge yet, but payments is. You need to move just the payments commits onto `main`, without the auth commits:

```
Before:
main:              A -- B
                         \
feature/auth:             C -- D
                                 \
feature/payments:                 E -- F
```

You want:
```
After:
main:              A -- B
                         \           \
feature/auth:             C -- D      |
                                       |
feature/payments:                 E' -- F' (rebased onto main, no auth dependency)
```

---

## 4.2 The `--onto` Syntax

```bash
git rebase --onto <newbase> <upstream> <branch>
```

| Argument | Meaning |
|----------|---------|
| `<newbase>` | Where to put the commits (the new parent) |
| `<upstream>` | Start of the range to move — exclusive (this commit is NOT moved) |
| `<branch>` | End of the range / the branch pointer to update |

**Example — Move payments off auth, onto main:**

```bash
git rebase --onto main feature/auth feature/payments
```

"Take commits on `feature/payments` that are NOT on `feature/auth`, and replay them on top of `main`."

**Try it:**
```bash
cd ~/git-training-sandbox/sandbox-workspace

git switch -c feature/auth-demo
echo "// auth" >> src/auth.js
git add src/auth.js && git commit -m "feat: auth base"

git switch -c feature/payments-on-auth
echo "// payments" >> src/router.js
git add src/router.js && git commit -m "feat: payments (built on auth)"

git log --oneline --graph --all --decorate

git rebase --onto main feature/auth-demo feature/payments-on-auth

git log --oneline --graph --all --decorate    # payments now extends from main
```

---

## 4.3 Other `--onto` Use Cases

**Remove commits from the middle of a branch** (`A-B-C-D-E`, remove `C`):
```bash
git rebase --onto B C
# "Put everything after C (i.e. D and E) on top of B"
```

**Move a single commit to a different branch:**
```bash
git rebase --onto main HEAD~1
# Take only the last commit and replay it on main
```

**Fix a wrong branch base** (branched from `develop` but should have branched from `main`):
```bash
git rebase --onto main develop feature/my-feature
```

---

## 4.4 Module 04 Exercises

### Setup

```bash
bash modules/04-rebasing/exercises/setup.sh
cd ~/git-training-sandbox/ex04
```

After setup, `feature/reporting` has this history:
```
* test: add report tests
* wip working on report still
* wip: add export function
* wip: add format function
* wip: start report module
* ... (main commits)
```

Your goal: produce exactly **2 clean commits**:
1. `feat: add report module with generate, format, and export`
2. `test: add report module tests`

---

### Task 1 — Inspect the Branch

```bash
git switch feature/reporting
git log --oneline
git log --oneline main..feature/reporting     # just the feature commits (5 total)
```

---

### Task 2 — Interactive Rebase to Squash

```bash
git rebase -i HEAD~5
```

In the editor, change the todo list to:
```
pick <hash> wip: start report module
fixup <hash> wip: add format function
fixup <hash> wip: add export function
fixup <hash> wip working on report still
pick <hash> test: add report tests
```

Save and close.

---

### Task 3 — Reword the First Commit

The first commit still has the message "wip: start report module". Fix it:

```bash
git rebase -i HEAD~2
```

Change `pick` to `reword` for the first commit. When the editor opens for the message, change it to:
```
feat: add report module with generate, format, and export
```

---

### Task 4 — Verify the Result

```bash
git log --oneline
```

Expected output:
```
<hash> test: add report module tests
<hash> feat: add report module with generate, format, and export
<hash> ... (main commits)
```

```bash
git show HEAD~1 --stat    # feat commit should show only src/report.js
git show HEAD --stat      # test commit should show only tests/report.test.js
```

---

### Task 5 — Rebase onto Latest Main

Simulate main receiving a new commit, then rebase your clean branch on top:
```bash
git switch main
echo "// updated" >> src/app.js
git add src/app.js && git commit -m "refactor: update app.js"

git switch feature/reporting
git rebase main
git log --oneline --graph --all --decorate    # feature extends cleanly from latest main
```

---

### Success Criteria

- [ ] `git log --oneline main..feature/reporting` shows exactly 2 commits
- [ ] No commit message contains "wip" (case-insensitive)
- [ ] `git show HEAD~1` shows only `src/report.js` changes
- [ ] `git show HEAD` shows only `tests/report.test.js` changes
- [ ] Feature branch is based on the latest main commit

### Solution

See [`exercises/solution.sh`](exercises/solution.sh) for the scripted equivalent.  
Note: Interactive rebase cannot be fully automated. The solution script creates a clean branch from scratch as the equivalent result.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| `rebase --onto <newbase> <upstream> <branch>` | Move commits to a completely different base |
| Disentangle branches | Move only the commits that don't belong to another branch |
| Remove middle commits | Use `--onto` to skip specific commits in a range |

---

## Further Reading

- [git rebase --onto](https://git-scm.com/docs/git-rebase#Documentation/git-rebase.txt---onto-ltnewbasegt) — `--onto` reference
- [Advanced Merging](https://git-scm.com/book/en/v2/Git-Tools-Advanced-Merging) — complex rebase scenarios

---

**Previous:** [4.3 Rebase vs Merge](03-rebase-vs-merge.md) | **Next:** [Module 05 — Cherry Picking](../05-cherry-picking/01-basic-cherry-pick.md)

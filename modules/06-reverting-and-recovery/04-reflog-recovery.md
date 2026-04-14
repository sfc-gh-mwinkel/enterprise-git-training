# Lesson 6.4: Reflog Recovery and Module Exercises

## Learning Objectives

By the end of this lesson you will be able to:
- Read reflog output to understand every movement of HEAD
- Recover commits lost to `git reset --hard`
- Recover after a bad rebase or a deleted branch
- Complete the Module 06 hands-on exercises

---

## Prerequisites

- **Completed:** Lessons 6.1–6.3

---

## 4.1 What Is the Reflog?

The **reflog** (reference log) is git's internal record of every time HEAD or a branch pointer moved. Every commit, checkout, reset, rebase, merge, and cherry-pick is logged. The reflog is **local** — it is never pushed to remotes.

```bash
git reflog              # show HEAD reflog (most recent first)
git reflog show main    # show reflog for a specific branch
```

Sample output:
```
abc1234 (HEAD -> main) HEAD@{0}: reset: moving to HEAD~3
def5678 HEAD@{1}: commit: feat: add token refresh
ghi9012 HEAD@{2}: commit: feat: add delete user endpoint
jkl3456 HEAD@{3}: commit: fix: add token validation
mno7890 HEAD@{4}: commit: feat: add API module
```

`HEAD@{1}` was where HEAD was one operation ago. `HEAD@{3}` was three operations ago.

> **Key concept:** The reflog is your safety net. Even after `git reset --hard`, your commits are still in git's object database — they just have no branch pointing to them. The reflog shows you how to find them again. Entries expire after 90 days (30 days for unreachable commits).

---

## 4.2 Recovering from `git reset --hard`

You ran `git reset --hard HEAD~3` and lost 3 commits. Here is how to get them back:

```bash
# 1. Find the commit hash before the reset
git reflog
# abc1234 HEAD@{0}: reset: moving to HEAD~3       ← the reset
# def5678 HEAD@{1}: commit: feat: add token refresh   ← the commit we want

# 2a. Recover in place
git reset --hard def5678

# 2b. Or recover into a new branch first (safer — lets you verify before resetting main)
git switch -c recovery/after-reset def5678
git log --oneline                              # verify the commits are back
git switch main
git reset --hard recovery/after-reset
git branch -d recovery/after-reset
```

**Try it:**
```bash
cd ~/git-training-sandbox/ex06
git log --oneline
git reset --hard HEAD~3
git log --oneline                 # three commits are "gone"
git reflog
# Find the hash that was HEAD before the reset
HASH=$(git reflog | grep "commit:" | head -1 | awk '{print $1}')
git reset --hard $HASH
git log --oneline                 # commits are back
```

---

## 4.3 Recovering After a Bad Rebase

A rebase went wrong and you want the pre-rebase state:

```bash
git reflog
# abc1234 HEAD@{5}: rebase: checkout main   ← rebase start
# def5678 HEAD@{6}: commit: your last commit before rebase   ← this is what we want

git reset --hard HEAD@{6}
# OR
git switch -c rescue HEAD@{6}
```

---

## 4.4 Recovering a Deleted Branch

You deleted a branch and immediately regretted it:

```bash
git reflog
# Find the last commit that was on the deleted branch:
# abc1234 HEAD@{3}: commit: feat: the feature I deleted

git switch -c recovered-branch abc1234
```

---

## 4.5 Reflog Syntax

```bash
HEAD@{0}              # current HEAD
HEAD@{1}              # previous HEAD position
HEAD@{10 minutes ago} # HEAD 10 minutes ago
HEAD@{yesterday}      # HEAD yesterday
main@{2}              # main, 2 moves ago
main@{1 week ago}     # main as it was 1 week ago
```

---

## 4.6 Module 06 Exercises

### Setup

```bash
bash modules/06-reverting-and-recovery/exercises/setup.sh
cd ~/git-training-sandbox/ex06
```

The repo has 5 commits:
```
feat: add deleteUser
feat: add updateUser
feat: add payment module
feat: add user module
chore: project setup
```

---

### Task 1 — Safe Revert on a "Shared" Branch

The payment module was added by mistake and must be removed — but you cannot rewrite history (this is a shared branch):

```bash
git log --oneline                                      # find the payment commit hash
git revert <hash-of-feat: add payment module>
git log --oneline                                      # 6 commits now
git show HEAD                                          # shows the inverse diff
```

---

### Task 2 — Revert the Revert

Actually, the payment module is needed. Revert your revert:

```bash
git revert HEAD
git log --oneline                                      # 7 commits
ls src/                                                # payments.js is back
```

---

### Task 3 — Soft Reset to Combine Commits

Combine the last two commits into one:

```bash
git reset --soft HEAD~2                                # uncommit last 2, keep staged
git status                                             # both changes are staged
git commit -m "feat: add updateUser and deleteUser"
git log --oneline
```

---

### Task 4 — The Accidental Hard Reset (and Recovery)

```bash
git reset --hard HEAD~3
git log --oneline                                      # only 3 commits remain!
ls src/                                                # some files are gone
```

Recover using the reflog:

```bash
git reflog                                             # find the commit before the reset
git reset --hard <hash-from-reflog>
git log --oneline                                      # all commits restored
```

---

### Task 5 — git restore Practice

```bash
echo "// debug" >> src/users.js
echo "// debug" >> src/app.js
git status

git add src/users.js                                   # stage one file
git status

git restore --staged src/users.js                      # unstage it
git status

git restore src/users.js src/app.js                   # discard both changes
git status                                             # clean working tree
```

---

### Success Criteria

- [ ] Task 1: `git log --oneline` shows a revert commit; payment content is removed
- [ ] Task 2: `src/payments.js` is restored after reverting the revert
- [ ] Task 4: `git reflog` helped you recover all commits after the hard reset
- [ ] Task 5: `git status` shows a clean working tree after `git restore`

### Solution

See [`exercises/solution.sh`](exercises/solution.sh) for the scripted equivalent.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Reflog | Local record of every HEAD movement — your safety net |
| `HEAD@{N}` | Where HEAD was N operations ago |
| Recovering lost commits | `git reflog` → find the hash → `git reset --hard <hash>` |
| Recover deleted branch | `git switch -c recovered <hash-from-reflog>` |
| Reflog expiry | Entries expire after 90 days (30 days unreachable) |

---

## Further Reading

- [git reflog](https://git-scm.com/docs/git-reflog) — full reference
- [Maintenance and Data Recovery](https://git-scm.com/book/en/v2/Git-Internals-Maintenance-and-Data-Recovery) — reflog and object recovery

---

**Previous:** [6.3 git restore](03-git-restore.md) | **Next:** [Module 07 — Enterprise Branch Strategies](../07-enterprise-branch-strategies/01-gitflow.md)

# Module 06 Exercise — Reverting and Recovery

## Goal

Practice `git revert` on a shared branch, `git reset` to undo local mistakes, and use `git reflog` to recover from a destructive `reset --hard`.

## Setup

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

## Tasks

### Task 1 — Safe Revert on a "Shared" Branch

Pretend `main` is a shared branch. The payment module was added by mistake and should be removed — but you cannot rewrite history.

Revert the payment commit:
```bash
git log --oneline                                    # find the payments commit hash
git revert <hash-of-feat: add payment module>
```

Verify:
```bash
git log --oneline                                    # 6 commits now (revert added)
ls src/                                              # payments.js should still exist but be reverted
git show HEAD                                        # shows the inverse diff
cat src/payments.js                                  # file should be empty or gone
```

---

### Task 2 — Revert the Revert (Undo an Undo)

Realize the payment module was actually needed. Revert your revert:

```bash
git revert HEAD            # revert the revert commit
git log --oneline          # 7 commits now
ls src/                    # payments.js is back
```

---

### Task 3 — Soft Reset

You want to combine the last two commits into one:

```bash
git reset --soft HEAD~2         # uncommit last 2, keep changes staged
git status                      # both changes are staged
git commit -m "feat: add updateUser and deleteUser"
git log --oneline
```

---

### Task 4 — The Accidental Hard Reset (and Recovery)

Now for the big one. Run this command:

```bash
git reset --hard HEAD~3
```

Check the damage:
```bash
git log --oneline               # only 3 commits remain!
ls src/                         # users.js is back to only having getUser
```

Three commits are "gone." Recover them using reflog:

```bash
git reflog                      # find the commit hash before the reset
```

Look for the line that says `HEAD@{1}: commit: feat: add updateUser and deleteUser`
or similar. Find the hash you want to go back to.

```bash
git reset --hard <hash-from-reflog>    # recover!
git log --oneline                       # all commits are back
```

Alternatively, recover into a new branch first (safer):
```bash
git switch -c recovery/after-hard-reset <hash-from-reflog>
git log --oneline
git switch main
git reset --hard recovery/after-hard-reset
git branch -d recovery/after-hard-reset
```

---

### Task 5 — git restore Practice

Make some changes without committing, then discard them selectively:

```bash
echo "// debug" >> src/users.js
echo "// debug" >> src/app.js
git status
```

Stage one file but not the other:
```bash
git add src/users.js
git status
```

Unstage it:
```bash
git restore --staged src/users.js
git status
```

Discard both files' changes:
```bash
git restore src/users.js src/app.js
git status                          # clean working tree
```

---

---

### Task 6 — git clean

`git restore` only touches tracked files. Untracked files (build output, generated files, editor temp files) need `git clean`.

Create some untracked noise:
```bash
echo "// generated" > src/build-artifact.js
mkdir -p tmp && echo "cache" > tmp/cache.log
git status
```

**Always do a dry-run first:**
```bash
git clean -nfd       # -n = dry-run, -f = force, -d = include directories
```

Review the list, then actually remove:
```bash
git clean -fd
git status           # working tree clean, no untracked files
```

> **Note:** `git clean` is irreversible — untracked files are not in git's object
> store and cannot be recovered from reflog. The `-n` dry-run is not optional.

---

## Success Criteria

- [ ] Task 1: `git log --oneline` shows a revert commit and `src/payments.js` content is removed
- [ ] Task 2: `src/payments.js` is restored after reverting the revert
- [ ] Task 4: `git reflog` shows the reset and you successfully recovered the lost commits
- [ ] Task 5: `git status` shows a clean working tree after using `git restore`
- [ ] Task 6: `git clean -nfd` previews files, then `git clean -fd` removes them

## Solution

See [solution.sh](solution.sh)

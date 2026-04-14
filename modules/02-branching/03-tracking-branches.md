# Lesson 2.3: Tracking Branches and Module Exercises

## Learning Objectives

By the end of this lesson you will be able to:
- Explain what a tracking relationship is and why it matters
- Set up tracking for new and existing branches
- Read `git branch -vv` output to understand ahead/behind status
- Understand and recover from detached HEAD state
- Complete the Module 02 hands-on exercise

---

## Prerequisites

- **Completed:** Lessons 2.1–2.2
- Sandbox initialized (`bash scripts/init-training.sh`)

---

## 3.1 What Is a Tracking Branch?

A **tracking branch** (or "upstream") is a link between a local branch and a remote-tracking branch. Once set up, git knows:

- Where to push by default (no need to specify `origin feature/auth` every time)
- Where to pull from
- How many commits ahead/behind you are compared to the remote

```bash
git branch -vv
# * feature/auth  d1e5c9a [origin/feature/auth: ahead 2] feat: add auth module
#   main          8b4a2f1 [origin/main] docs: add CHANGELOG
```

| Status | Meaning |
|--------|---------|
| `ahead 2` | You have 2 local commits not yet pushed |
| `behind 3` | The remote has 3 commits you haven't pulled |
| `ahead 1, behind 2` | Both you and the remote have diverged |
| (no indicator) | In sync |

> **Key concept:** `git branch -vv` is your go-to command for understanding the relationship between your local branches and the remote. Run it before pushing or pulling to know exactly where you stand.

---

## 3.2 Setting Up Tracking

### When Pushing for the First Time

```bash
git switch -c feature/auth
# do work, commit...
git push -u origin feature/auth      # push and set up tracking in one step
```

### After the Branch Already Exists

```bash
git branch --set-upstream-to=origin/feature/auth feature/auth
git branch -u origin/feature/auth    # shorthand — works for current branch
```

### What Cloning Does Automatically

When you clone a repo, the default branch (`main`) is automatically set to track `origin/main`. You do not need to set this up manually.

---

## 3.3 Typical Daily Workflow

```bash
git fetch --prune                    # update remote view, remove stale refs
git log main..origin/main            # see what is new on the remote
git switch main
git merge --ff-only origin/main      # fast-forward only (safe — no divergence)
```

Or more simply:
```bash
git pull --rebase origin main
```

---

## 3.4 Detached HEAD State

If you check out a commit hash directly (not a branch name), you enter **detached HEAD** state:

```bash
git switch --detach abc1234
# HEAD is now at abc1234...
# You are in 'detached HEAD' state.
# If you want to create a new branch to retain commits you create, you may
# do so (now or later) by using -c with the switch command.
```

In detached HEAD, any commits you make are not attached to a branch — they can become unreachable (and eventually garbage collected) once you switch to another branch.

**To save work done in detached HEAD:**
```bash
git switch -c rescue-branch         # create a branch at the current detached position
```

**To simply return to normal:**
```bash
git switch main
```

> **Key concept:** Detached HEAD is not an error — it is useful for inspecting old commits. The danger is *committing* in detached HEAD without immediately creating a branch to capture the work.

**Try it:**
```bash
OLD_COMMIT=$(git log --oneline -5 | tail -1 | awk '{print $1}')
git switch --detach $OLD_COMMIT      # enter detached HEAD
git status                           # see the warning message
git switch main                      # return to main
```

---

## 3.5 Module 02 Exercises

### Setup

```bash
bash modules/02-branching/exercises/setup.sh
cd ~/git-training-sandbox/sandbox-workspace
```

This leaves you on `main` in the sandbox workspace with a remote (`sandbox-origin.git`).

---

### Task 1 — Create a Feature Branch

```bash
git branch -vv                       # see current branches and tracking
git switch -c feature/user-profile
git branch -v                        # confirm you're on the new branch
```

---

### Task 2 — Add Commits to Your Branch

**Commit 1 — Add a user model:**
```bash
cat > src/user.js << 'EOF'
function createUser(name, email) {
  return { id: Date.now(), name, email, createdAt: new Date() };
}
module.exports = { createUser };
EOF
git add src/user.js
git commit -m "feat: add user model"
```

**Commit 2 — Add a test:**
```bash
mkdir -p tests
cat > tests/user.test.js << 'EOF'
const { createUser } = require('../src/user');
const u = createUser('Alice', 'alice@example.com');
console.assert(u.name === 'Alice', 'user has correct name');
console.assert(u.email === 'alice@example.com', 'user has correct email');
console.log('User tests passed.');
EOF
git add tests/user.test.js
git commit -m "test: add user model tests"
```

---

### Task 3 — Push with Tracking

```bash
git push -u origin feature/user-profile
git branch -vv
```

You should see:
```
* feature/user-profile abc1234 [origin/feature/user-profile] test: add user model tests
```

---

### Task 4 — Simulate Remote Activity

Simulate a teammate pushing a commit to the same remote branch:
```bash
git clone ~/git-training-sandbox/sandbox-origin.git /tmp/teammate-workspace
cd /tmp/teammate-workspace
git config user.name "Teammate"
git config user.email "teammate@example.com"
git switch feature/user-profile
echo "// reviewed" >> src/user.js
git add src/user.js
git commit -m "chore: add review comment"
git push origin feature/user-profile
cd ~/git-training-sandbox/sandbox-workspace
```

Fetch and integrate the teammate's change:
```bash
git fetch origin
git log --oneline feature/user-profile..origin/feature/user-profile   # see new commit
git pull --rebase
git log --oneline
```

---

### Task 5 — Merge to Main and Clean Up

```bash
git switch main
git merge --no-ff feature/user-profile -m "feat: merge user-profile feature"
git log --oneline --graph

git push origin main

git branch -d feature/user-profile
git push origin --delete feature/user-profile
git fetch --prune
git branch -a                         # confirm no feature/user-profile remains
```

---

### Success Criteria

- [ ] `git branch -vv` showed `[origin/feature/user-profile]` tracking in Task 3
- [ ] `git log --oneline --graph` shows the `--no-ff` merge commit
- [ ] `git branch -a` shows no remaining `feature/user-profile` branches

### Solution

See [`exercises/solution.sh`](exercises/solution.sh) for the scripted equivalent.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Tracking branch | A link telling git where to push/pull by default |
| `git branch -vv` | See all tracking relationships and ahead/behind counts |
| `git push -u` | Set up tracking when pushing for the first time |
| Detached HEAD | Inspecting old commits — safe to look, dangerous to commit |
| `git switch -c rescue-branch` | Save work done in detached HEAD |

---

## Further Reading

- [Tracking Branches](https://git-scm.com/book/en/v2/Git-Branching-Remote-Branches#_tracking_branches) — upstream configuration
- [git branch -vv](https://git-scm.com/docs/git-branch) — branch listing with tracking info
- [Detached HEAD](https://git-scm.com/docs/git-checkout#_detached_head) — what it means and how to recover

---

**Previous:** [2.2 Remote Branches](02-remote-branches.md) | **Next:** [Module 03 — Merging](../03-merging/01-fast-forward-merge.md)

# Module 01 Exercise — Foundations

## Goal

Build a structured commit history from scratch, then explore it using git log, diff, show, and blame.

## Setup

```bash
bash modules/01-foundations/exercises/setup.sh
```

This creates a fresh repository at `~/git-training-sandbox/ex01/` with a starter file and no commits.

## Tasks

### Task 1 — Initialize and Configure

Navigate to the exercise repo:
```bash
cd ~/git-training-sandbox/ex01
```

Set your local identity:
```bash
git config user.name "Your Name"
git config user.email "you@example.com"
```

Verify:
```bash
git config --list --local
```

---

### Task 2 — Make Your First Commit

Check the current state:
```bash
git status
```

Stage the `README.md` file and commit it:
```bash
git add README.md
git commit -m "docs: initial README"
```

Confirm:
```bash
git log --oneline
```

---

### Task 3 — Use Interactive Staging

The file `app.js` has multiple changes. Stage only the logging lines (not the config lines) using interactive staging:

```bash
git add -p app.js
```

After staging, check what will be committed vs what is still unstaged:
```bash
git diff --staged      # what is going into the commit
git diff               # what is NOT staged
```

Commit only the staged changes:
```bash
git commit -m "feat: add logging to app"
```

---

### Task 4 — Complete the History

Stage and commit the remaining changes in `app.js`:
```bash
git add app.js
git commit -m "feat: add configuration loading"
```

Add the `utils.js` file in its own commit:
```bash
git add utils.js
git commit -m "feat: add utility functions"
```

Add the `tests/` directory:
```bash
git add tests/
git commit -m "test: add initial test suite"
```

---

### Task 5 — Read History

View the full graph:
```bash
git log --oneline --graph --decorate
```

Show the details of the third commit:
```bash
git show HEAD~2
```

See which lines of `app.js` were changed by which commits:
```bash
git blame app.js
```

Find all commits that touched `utils.js`:
```bash
git log --oneline -- utils.js
```

---

### Task 6 — Amend

You realize the last commit message should say "test: add test suite for app and utils". Fix it:

```bash
git commit --amend -m "test: add test suite for app and utils"
git log --oneline
```

---

---

### Task 7 — Code Archaeology

`git log` is a powerful search tool — not just a history viewer.

**Find when a string was introduced or removed** (`-S` pickaxe):
```bash
git log --oneline -S "stop"          # which commit added/removed the word "stop"
git log --oneline -S "formatDate"    # trace when formatDate first appeared
```

This answers: *"When was this function/variable/string added?"*

**Search commit messages:**
```bash
git log --oneline --grep="test"
git log --oneline --grep="feat"
```

**Filter by author or date:**
```bash
git log --oneline --author="Git Trainee"
git log --oneline --since="1 hour ago"
```

> `-S` is called the "pickaxe". It searches the actual diff content, not just
> commit messages — invaluable for finding exactly which commit introduced a
> bug, a function call, or a specific string.

---

## Success Criteria

- [ ] `git log --oneline` shows at least 5 commits
- [ ] `git diff HEAD~1 HEAD` shows only the test file change in the last commit
- [ ] `git blame app.js` shows multiple different commits authoring different lines
- [ ] `git show HEAD~2` shows the full diff for the third commit
- [ ] `git log -S "stop"` returns the commit that added the `stop()` function

## Solution

See [solution.sh](solution.sh) for the complete command sequence.

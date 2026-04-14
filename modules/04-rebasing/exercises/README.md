# Module 04 Exercise — Rebasing

## Goal

Use interactive rebase to transform a messy, WIP-laden branch into two clean, logical commits — ready for code review.

## Setup

```bash
bash modules/04-rebasing/exercises/setup.sh
cd ~/git-training-sandbox/ex04
```

After setup, `feature/reporting` has this history:

```
* abc1234 (feature/reporting) test: add report tests
* def5678 wip working on report still
* ghi9012 wip: add export function
* jkl3456 wip: add format function
* mno7890 wip: start report module
* ... (main commits)
```

Your goal: produce exactly **2 clean commits**:
1. `feat: add report module with generate, format, and export`
2. `test: add report module tests`

## Tasks

### Task 1 — Inspect the Branch

```bash
git switch feature/reporting
git log --oneline
git log --oneline main..feature/reporting    # just the feature commits
```

Note there are 5 commits on the feature branch (on top of main).

---

### Task 2 — Interactive Rebase

Start an interactive rebase of the last 5 commits:
```bash
git rebase -i HEAD~5
```

Your editor opens. The current list:
```
pick <hash> wip: start report module
pick <hash> wip: add format function
pick <hash> wip: add export function
pick <hash> wip working on report still
pick <hash> test: add report tests
```

Modify it to:
```
pick <hash> wip: start report module
fixup <hash> wip: add format function
fixup <hash> wip: add export function
fixup <hash> wip working on report still
pick <hash> test: add report tests
```

Save and close the editor. Git will replay the commits, combining the first four into one.

---

### Task 3 — Reword the First Commit

After the fixup, the first commit still has the message "wip: start report module". Fix it:

```bash
git rebase -i HEAD~2
```

Change `pick` to `reword` for the first commit:
```
reword <hash> wip: start report module
pick <hash> test: add report tests
```

When your editor opens for the commit message, change it to:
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
<hash> feat: add stop function
<hash> feat: add logging utility
<hash> chore: initial setup
```

Verify the content is correct:
```bash
git show HEAD~1 --stat    # feat commit should show src/report.js
git show HEAD --stat      # test commit should show tests/report.test.js
```

---

### Task 5 — Rebase onto Latest Main

Simulate main receiving a new commit:
```bash
git switch main
echo "// updated" >> src/app.js
git add src/app.js
git commit -m "refactor: update app.js"
git switch feature/reporting
```

Rebase the feature branch onto the new main:
```bash
git rebase main
git log --oneline --graph --all --decorate
```

The feature branch should now extend cleanly from the latest main commit.

---

### Task 6 — Push Safely After Rebase

After rebasing a feature branch, a normal `git push` will be rejected because the remote branch has diverged. The naive fix is `--force`, but that overwrites anything a teammate may have pushed since you last fetched.

Use `--force-with-lease` instead:

```bash
git push --force-with-lease origin feature/reporting-clean
```

This succeeds **only** if the remote branch tip still matches your local tracking ref. If someone else pushed in the meantime, git refuses and you fetch first.

Try the failure case:
```bash
# Simulate a teammate pushing directly to the remote
git push origin feature/reporting-clean       # first push (sets the remote)

# Now rebase again (rewrites hashes)
git rebase main

# --force would blindly overwrite; --force-with-lease detects the mismatch
git push --force-with-lease origin feature/reporting-clean
```

**Rule:** any time you rebase a branch that has already been pushed, use `--force-with-lease`, never bare `--force`.

---

## Success Criteria

- [ ] `git log --oneline main..feature/reporting` shows exactly 2 commits
- [ ] No commit message contains "wip"
- [ ] `git show HEAD~1` shows only `src/report.js` changes
- [ ] `git show HEAD` shows only `tests/report.test.js` changes
- [ ] Feature branch is based on the latest main commit

## Solution

See [solution.sh](solution.sh)

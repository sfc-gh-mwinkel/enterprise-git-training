# Module 03 Exercise — Merging

## Goal

Experience all three major merge scenarios: fast-forward, three-way, and conflict resolution. Then compare `--squash` vs `--no-ff`.

## Setup

```bash
bash modules/03-merging/exercises/setup.sh
cd ~/git-training-sandbox/ex03
```

After setup, your history looks like this:

```
* abc1234 (HEAD -> main) feat: add validation placeholder on main
* def5678 feat: add truncate utility with type check
| * ghi9012 (feature/validation) feat: add validation module
|/
* jkl3456 feat: add capitalize utility
* mno7890 chore: initial project
```

Both `main` and `feature/validation` have modified `src/validation.js` differently.

## Tasks

### Task 1 — Inspect Before Merging

See what is different between the branches:
```bash
git log --oneline --graph --all --decorate
git diff main..feature/validation
git diff main...feature/validation   # changes on feature/validation since it branched
```

---

### Task 2 — Attempt the Merge (Produce a Conflict)

```bash
git switch main
git merge feature/validation
# CONFLICT (content): Merge conflict in src/validation.js
```

Check status:
```bash
git status
```

Examine the conflict:
```bash
cat src/validation.js
```

---

### Task 3 — Resolve the Conflict

Edit `src/validation.js` to combine both versions — keep the regex from main AND add the `isRequired` function from the feature branch:

```javascript
function isEmail(value) {
  return typeof value === 'string' && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);
}

function isRequired(value) {
  return value !== null && value !== undefined && value !== '';
}

module.exports = { isEmail, isRequired };
```

Stage and complete the merge:
```bash
git add src/validation.js
git commit
# Accept the default merge commit message
```

View the result:
```bash
git log --oneline --graph --all --decorate
```

---

### Task 4 — Create a New Branch for Squash Comparison

Reset to before the merge (we want to see the difference):

```bash
git reset --hard HEAD~1    # undo the merge commit
git log --oneline --graph --all --decorate
```

Create a new experiment branch and re-apply the same change:

```bash
git switch -c experiment/squash-test main
```

Now merge feature/validation using `--squash`:
```bash
git merge --squash feature/validation
git status     # all changes are staged but NOT committed yet
git diff --staged
git commit -m "feat: merge validation module (squashed)"
```

---

### Task 5 — Compare Results

Do `--no-ff` on a fresh branch:
```bash
git switch -c experiment/no-ff-test main
git merge --no-ff feature/validation
# Resolve the conflict again, then commit
git add src/validation.js
git commit -m "feat: merge validation module"
```

Compare the graphs:
```bash
git log --oneline --graph --all --decorate
```

Note the difference:
- `--squash` branch: linear, no branch structure visible
- `--no-ff` branch: explicit merge commit showing the branch was merged

---

## Success Criteria

- [ ] You successfully resolved the merge conflict manually
- [ ] `git log --oneline --graph` shows the merge commit with two parents
- [ ] You can articulate the difference between `--squash` and `--no-ff` in output

## Solution

See [solution.sh](solution.sh)

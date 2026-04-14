# Scenario 06 — Stash: Interrupted Workflow

**Modules exercised:** 01, 02, 06

---

## Situation

You are mid-way through implementing `searchUsers()` on a `feature/search` branch. The changes are **not committed** — just sitting in your working tree.

A bug report comes in: `login()` crashes on empty passwords and it is happening in production on `main`. You need to fix it **right now** without losing your in-progress work.

---

## Setup

```bash
bash scenarios/06-stash-interrupted-workflow/setup.sh
cd ~/git-training-sandbox/scenario06
```

After setup:
- `main` has 2 commits (api + cache modules)
- You are on `feature/search` with **uncommitted changes** to `src/api.js`
- `login()` in `src/auth.js` does not guard against empty passwords

---

## Tasks

### Task 1 — Inspect Your WIP

```bash
git status
git diff src/api.js      # see what you have so far
```

---

### Task 2 — Stash the Work in Progress

Save your current changes with a descriptive message:

```bash
git stash push -m "WIP: searchUsers implementation"
```

Verify the working tree is clean:
```bash
git status               # should show nothing to commit
git stash list           # should show your stash entry
```

---

### Task 3 — Fix the Bug on Main

Switch to main and apply the hotfix:

```bash
git switch main
```

Edit `src/auth.js` to guard against empty credentials:
```js
function login(user, pass) {
  if (!user || !pass) return false;
  return user === 'admin' && pass === 'secret';
}
```

```bash
git add src/auth.js
git commit -m "fix: reject empty credentials in login"
git log --oneline
```

---

### Task 4 — Restore Your WIP

Return to your feature branch and pop the stash:

```bash
git switch feature/search
git stash pop
```

Verify your work-in-progress is back:
```bash
git diff HEAD src/api.js      # searchUsers changes are restored
git status
```

Finish and commit:
```bash
git add src/api.js
git commit -m "feat: add searchUsers to API"
```

---

### Task 5 — Stash Branch (Advanced)

If a stash conflicts badly with the current branch, create a fresh branch from it:

```bash
git stash push -m "experimental: alternate search"
git stash branch feature/search-alt stash@{0}
```

This creates a new branch at the commit where the stash was made, applies the stash cleanly, and drops it.

```bash
git log --oneline --graph --all --decorate
```

---

### Bonus — Stash Partial Changes

You can stash only some files:
```bash
git stash push -m "only auth changes" -- src/auth.js
```

Or interactively choose hunks:
```bash
git stash push -p
```

---

## Success Criteria

- [ ] `git stash list` shows the saved stash after Task 2
- [ ] `fix: reject empty credentials in login` appears on `main`'s log
- [ ] `feature/search` has the `feat: add searchUsers` commit after Task 4
- [ ] `git stash list` is empty after `stash pop`
- [ ] `feature/search-alt` branch exists after Task 5

## Solution

See [solution.sh](solution.sh)

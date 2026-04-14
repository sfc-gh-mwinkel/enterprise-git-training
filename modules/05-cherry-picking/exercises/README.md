# Module 05 Exercise — Cherry Picking

## Goal

Backport a security fix from `main` to the `release/1.x` branch without bringing in the unrelated feature commits.

## Setup

```bash
bash modules/05-cherry-picking/exercises/setup.sh
cd ~/git-training-sandbox/ex05
```

After setup, the history looks like:

```
* abc1234 (HEAD -> main) feat: add token refresh to auth
* def5678 feat: add delete user endpoint
* ghi9012 fix: add token validation to auth   <-- THIS is what you need
* jkl3456 feat: add API module
* mno7890 feat: add basic auth
```

The `release/1.x` branch was cut before the token validation fix and only has:
```
* pqr3456 (release/1.x) feat: add logout to release branch
* mno7890 feat: add basic auth
```

You need the `fix: add token validation to auth` commit on `release/1.x` — but NOT the API module changes, delete endpoint, or token refresh feature.

## Tasks

### Task 1 — Find the Commit to Cherry Pick

```bash
git log --oneline --all --graph --decorate
```

Find the hash of the `fix: add token validation to auth` commit on main.

```bash
git log --oneline main | grep "token validation"
```

---

### Task 2 — Cherry Pick to the Release Branch

```bash
git switch release/1.x
git cherry-pick -x <hash-of-fix>
```

---

### Task 3 — Verify the Result

```bash
git log --oneline
git show HEAD
```

Confirm:
- The commit message includes "(cherry picked from commit ...)"
- Only `src/auth.js` was changed
- The token validation function is now in `src/auth.js` on `release/1.x`
- The `getUser`, `deleteUser`, and `refreshToken` functions are NOT present

```bash
cat src/auth.js
```

---

### Task 4 — Simulate a Conflict

Now let's see what happens when a cherry-pick conflicts. The commit `feat: add token refresh to auth` on main touches `src/auth.js`, which `release/1.x` has also modified (logout function).

Try cherry-picking it:
```bash
git cherry-pick -x $(git log --oneline main | grep "token refresh" | awk '{print $1}')
```

A conflict will occur. Resolve it by keeping BOTH the `logout` function from release/1.x AND the `refreshToken` function from main:

```bash
# Edit src/auth.js to contain:
# function login(...) - from base
# function validateToken(...) - from cherry-pick in Task 2
# function logout(...) - from release/1.x
# function refreshToken(...) - from this cherry-pick
```

Then:
```bash
git add src/auth.js
git cherry-pick --continue
```

---

### Task 5 — Final Verification

```bash
git log --oneline --graph --all --decorate
cat src/auth.js
```

Expected `release/1.x` has:
- `login`
- `validateToken` (backported)
- `logout` (release-specific)
- `refreshToken` (also backported)

---

## Success Criteria

- [ ] `release/1.x` contains `validateToken` via cherry-pick
- [ ] The cherry-picked commit message includes `(cherry picked from commit ...)`
- [ ] `main` is unchanged
- [ ] You resolved at least one cherry-pick conflict

## Solution

See [solution.sh](solution.sh)

# Lesson 5.4: When to Cherry Pick and Module Exercises

## Learning Objectives

By the end of this lesson you will be able to:
- Identify appropriate and inappropriate use cases for cherry-pick
- Choose between cherry-pick, merge, and rebase based on context
- Complete the Module 05 backport exercise

---

## Prerequisites

- **Completed:** Lessons 5.1–5.3

---

## 4.1 When Cherry-Pick Is the Right Tool

### Backporting a Bug Fix to a Release Branch

The most common enterprise use case. A fix lands in `main` and needs to go to an older supported release:

```bash
git switch release/2.1
git cherry-pick -x <fix-hash>
git push origin release/2.1
```

Always use `-x` to preserve the audit trail.

### Moving a Commit Made on the Wrong Branch

You committed a hotfix directly to `develop` instead of `main`:

```bash
git switch main
git cherry-pick -x <commit-on-develop>

git switch develop
git revert <commit-on-develop>    # optionally remove it from develop
```

### Selective Feature Promotion

A feature branch has 10 commits, but only 3 are ready for production. Cherry-pick just those:

```bash
git switch main
git cherry-pick -x <commit1> <commit2> <commit3>
```

### Emergency Patch Across Multiple Release Branches

A security fix needs to go to v1.x, v2.x, and v3.x:

```bash
HASH=<security-fix-hash>
git switch release/1.x && git cherry-pick -x $HASH && git push
git switch release/2.x && git cherry-pick -x $HASH && git push
git switch release/3.x && git cherry-pick -x $HASH && git push
```

---

## 4.2 When NOT to Cherry Pick

### When You Want the Full Feature

If you need all commits from a feature branch, use `merge` — not repeated cherry-picks.

### When Branches Will Eventually Merge Together

If `feature/auth` will eventually merge to `main`, don't cherry-pick individual commits now. The merge will re-introduce them, and git may create apparent duplicates.

### As a Substitute for a Proper Branching Strategy

If you are cherry-picking the same fixes to 5 branches repeatedly, your branching strategy is too complex. Consider trunk-based development.

### When the Context Is Too Different

If the target branch has diverged significantly, the cherry-pick may produce a correct diff but incorrect behavior. In these cases, a manual port (rewrite the fix for the target branch context) is safer.

---

## 4.3 Cherry Pick vs Merge vs Rebase — Quick Guide

| Situation | Tool |
|-----------|------|
| Integrate a completed feature | `merge` |
| Keep feature branch current with main | `rebase` |
| Apply a specific fix to an older branch | `cherry-pick` |
| Apply all commits from a branch, linearly | `rebase` then `merge --ff` |
| Apply a subset of commits from a branch | `cherry-pick` |
| Move commits to a different base | `rebase --onto` |

---

## 4.4 Module 05 Exercises

### Setup

```bash
bash modules/05-cherry-picking/exercises/setup.sh
cd ~/git-training-sandbox/ex05
```

After setup, the history looks like:

```
* (HEAD -> main) feat: add token refresh to auth
* feat: add delete user endpoint
* fix: add token validation to auth   <-- this is what you need
* feat: add API module
* feat: add basic auth
```

The `release/1.x` branch was cut before the token validation fix:
```
* (release/1.x) feat: add logout to release branch
* feat: add API module
* feat: add basic auth
```

You need `fix: add token validation to auth` on `release/1.x` — but NOT the API module, delete endpoint, or token refresh feature.

---

### Task 1 — Find the Commit to Cherry-Pick

```bash
git log --oneline --all --graph --decorate
git log --oneline main | grep "token validation"
```

Note the hash of the `fix: add token validation to auth` commit.

---

### Task 2 — Cherry-Pick to the Release Branch

```bash
git switch release/1.x
git cherry-pick -x <hash-of-fix>
```

---

### Task 3 — Verify the Result

```bash
git log --oneline
git show HEAD
cat src/auth.js
```

Confirm:
- The commit message includes `(cherry picked from commit ...)`
- Only `src/auth.js` was changed
- The `validateToken` function is now in `src/auth.js` on `release/1.x`
- The `getUser`, `deleteUser`, and `refreshToken` functions are NOT present

---

### Task 4 — Simulate a Conflict

Cherry-pick the `feat: add token refresh to auth` commit from main. This touches `src/auth.js`, which `release/1.x` has already modified (the logout function):

```bash
git cherry-pick -x $(git log --oneline main | grep "token refresh" | awk '{print $1}')
# --- conflict! ---
```

Resolve it by keeping ALL of: the `login` function, the `validateToken` you added in Task 2, the `logout` function from `release/1.x`, and the `refreshToken` function from this cherry-pick. Then:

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

`release/1.x` should contain:
- `login` (original)
- `validateToken` (backported in Task 2)
- `logout` (release-specific)
- `refreshToken` (backported in Task 4)

---

### Success Criteria

- [ ] `release/1.x` contains `validateToken` via cherry-pick with `(cherry picked from commit ...)` in the message
- [ ] `main` is unchanged
- [ ] You resolved at least one cherry-pick conflict

### Solution

See [`exercises/solution.sh`](exercises/solution.sh) for the scripted equivalent.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Primary use case | Backporting a specific fix to an older release branch |
| `-x` flag | Always use for backports — preserves audit trail |
| Don't cherry-pick when merging | If branches will eventually merge, cherry-picking causes duplicate commits |
| Repeated cherry-picks signal complexity | Consider whether your branching strategy needs simplification |

---

## Further Reading

- [git cherry-pick](https://git-scm.com/docs/git-cherry-pick) — complete reference
- [Maintaining a Project](https://git-scm.com/book/en/v2/Distributed-Git-Maintaining-a-Project) — cherry-pick in project maintenance context

---

**Previous:** [5.3 Cherry-Pick Conflicts](03-cherry-pick-conflicts.md) | **Next:** [Module 06 — Reverting and Recovery](../06-reverting-and-recovery/01-git-revert.md)

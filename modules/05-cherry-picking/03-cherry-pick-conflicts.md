# Lesson 5.3: Cherry-Pick Conflicts

## Learning Objectives

By the end of this lesson you will be able to:
- Recognize why cherry-pick conflicts occur
- Resolve a conflict during a cherry-pick operation
- Use `--continue`, `--skip`, `--abort`, and `--quit` correctly
- Handle deleted-file and rename conflicts during cherry-pick

---

## Prerequisites

- **Completed:** Lesson 5.2 — Cherry-Pick Ranges

---

## 3.1 When Conflicts Occur

A conflict during cherry-pick means the commit's changes cannot be applied cleanly because:

- The target branch has modified the same lines differently
- The file being changed doesn't exist on the target branch
- The file was renamed or moved on the target branch

```bash
git cherry-pick abc1234
# error: could not apply abc1234... fix: handle null token
# CONFLICT (content): Merge conflict in src/auth.js
# After resolving the conflicts, mark them with 'git add <paths>'
# and run 'git cherry-pick --continue'
```

The conflict markers look exactly like merge conflicts:
```
<<<<<<< HEAD
function validateToken(token) {
  return token.length > 8;
}
=======
function validateToken(token) {
  if (!token || typeof token !== 'string') return false;
  return token.startsWith('Bearer ') && token.length > 10;
}
>>>>>>> abc1234 (fix: handle null token)
```

---

## 3.2 Resolving a Cherry-Pick Conflict

```bash
# 1. Check which files conflict
git status

# 2. Edit the conflicted files — resolve the conflict markers

# 3. Stage the resolved files
git add src/auth.js

# 4. Continue the cherry-pick (opens editor for commit message)
git cherry-pick --continue
```

> **Key concept:** `git cherry-pick --continue` is analogous to `git rebase --continue` — never run `git commit` manually mid-cherry-pick.

**Try it:**
```bash
cd ~/git-training-sandbox/ex05
git switch release/1.x

REFRESH_HASH=$(git log --oneline main | grep "token refresh" | awk '{print $1}')
git cherry-pick -x $REFRESH_HASH
# --- conflict! ---
git status
# Edit src/auth.js to keep BOTH logout (from release/1.x) AND refreshToken (from main)
git add src/auth.js
git cherry-pick --continue
git log --oneline
```

---

## 3.3 Control Flow Commands

```bash
git cherry-pick --continue    # after resolving conflict, apply and move to next commit
git cherry-pick --skip        # skip this commit (discard it), move to next in range
git cherry-pick --abort       # abandon entire cherry-pick, restore HEAD to original state
git cherry-pick --quit        # stop cherry-pick but keep already-applied commits (no restore)
```

### When to Use `--skip`

Use `--skip` when the commit's changes are already present on the target branch:
```bash
git cherry-pick --skip
# Skipping abc1234...
```

### `--abort` vs `--quit`

| Command | Effect |
|---------|--------|
| `--abort` | Full restore — back to before the cherry-pick started |
| `--quit` | Stop here — already-applied commits from the range remain |

Use `--abort` to start over cleanly. Use `--quit` if you want to keep the partial result.

---

## 3.4 Handling a Deleted File Conflict

```
CONFLICT (modify/delete): src/legacy.js deleted in HEAD and modified in abc1234.
```

You must decide:
```bash
git rm src/legacy.js           # accept the deletion (the file stays gone)
# OR
git add src/legacy.js          # keep the modified version
git cherry-pick --continue
```

---

## 3.5 Range Conflicts

When cherry-picking a range (`A..B`), a conflict pauses the operation at the failing commit. The commits already applied before the conflict are in place. After resolving:

```bash
git add <conflicted-files>
git cherry-pick --continue      # continues with the remaining commits in the range
```

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Cherry-pick conflicts | Same markers as merge conflicts — edit, remove markers, stage, continue |
| `--continue` | Resume after resolving a conflict |
| `--skip` | Skip a commit (changes already present or intentionally omitted) |
| `--abort` | Cancel everything and restore to pre-cherry-pick state |
| `--quit` | Stop but keep partial results |

---

## Further Reading

- [git cherry-pick](https://git-scm.com/docs/git-cherry-pick) — `--continue`, `--skip`, `--abort` reference
- [Conflict resolution](https://git-scm.com/book/en/v2/Git-Branching-Basic-Branching-and-Merging#_basic_merge_conflicts) — conflict marker walkthrough

---

**Previous:** [5.2 Cherry-Pick Ranges](02-cherry-pick-range.md) | **Next:** [5.4 When to Cherry Pick and Exercises](04-when-to-cherry-pick.md)

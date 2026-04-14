# Conflict Resolution Cheatsheet

## What Causes a Conflict?

A conflict occurs when two branches modify the **same lines** of the same file in **different ways**. Git cannot automatically determine the correct resolution.

Conflicts can happen during:
- `git merge`
- `git rebase`
- `git cherry-pick`
- `git revert` (rarely)
- `git stash pop` / `git stash apply`

---

## Conflict Markers

```
<<<<<<< HEAD
function validateToken(token) {
  return token && token.length > 8;   // YOUR version (current branch)
}
=======
function validateToken(token) {
  if (!token || typeof token !== 'string') return false;
  return token.startsWith('Bearer ') && token.length > 10;  // INCOMING version
}
>>>>>>> feature/auth
```

| Section | Meaning |
|---------|---------|
| `<<<<<<< HEAD` | Start of YOUR current branch's version |
| `=======` | Divider between versions |
| `>>>>>>> branch-name` | End of incoming branch's version |

**You must remove ALL three marker lines** and leave the desired final content.

---

## Step-by-Step Resolution

```bash
# 1. Start the merge/rebase/cherry-pick
git merge feature/auth
# CONFLICT (content): Merge conflict in src/auth.js

# 2. See which files are conflicted
git status
# both modified: src/auth.js

# 3. Open the file and resolve the conflict
#    Edit to keep the right version (or combine both)
#    Remove ALL conflict markers: <<<<<<, =======, >>>>>>>

# 4. Verify no markers remain
grep -r "<<<<<<" .

# 5. Stage the resolved file
git add src/auth.js

# 6. Complete the operation
git merge --continue     # for merge
git rebase --continue    # for rebase
git cherry-pick --continue  # for cherry-pick
# OR for a plain merge:
git commit               # git pre-fills a merge message
```

---

## Aborting

```bash
git merge --abort        # cancel merge, restore pre-merge state
git rebase --abort       # cancel rebase, restore pre-rebase state
git cherry-pick --abort  # cancel cherry-pick
git stash pop --abort    # not available — use git checkout -m <file> instead
```

---

## Choosing a Side (Theirs or Ours)

For a single file, accept one side entirely without manual editing:

```bash
# Accept the incoming version (theirs) for a specific file
git checkout --theirs src/auth.js
git add src/auth.js

# Accept your current version (ours) for a specific file
git checkout --ours src/auth.js
git add src/auth.js
```

During a **rebase**, `--ours` and `--theirs` are swapped from what you might expect:
- `--ours` = the branch being rebased ONTO (e.g., main)
- `--theirs` = the commit being replayed (your feature branch)

---

## Using a Merge Tool

```bash
git mergetool                       # opens configured tool
git config --global merge.tool code # VS Code
git config --global merge.tool vimdiff
git config --global merge.tool meld  # Linux GUI
```

VS Code opens a 3-panel view:
- Left: Current (ours)
- Center: Working result
- Right: Incoming (theirs)

Click "Accept Current Change", "Accept Incoming Change", or "Accept Both Changes" for each conflict.

---

## Special Conflict Types

### File Deleted on One Side

```
CONFLICT (modify/delete): src/legacy.js deleted in feature/cleanup
and modified in HEAD.
```

Decision:
```bash
git rm src/legacy.js           # accept the deletion
# OR
git add src/legacy.js          # keep the modified version
```

### File Added on Both Sides

Both branches created a new file at the same path:
```
CONFLICT (add/add): Merge conflict in src/config.js
```

Edit the file, resolve markers, then `git add`.

### Rename/Move Conflict

```
CONFLICT (rename/rename): src/utils.js renamed to src/helpers.js in HEAD
and src/lib.js in feature/restructure
```

Choose the correct final path and name.

---

## Preventing Conflicts

| Practice | Impact |
|---|---|
| Keep branches short-lived | Reduces divergence |
| Rebase feature branches onto main frequently | Stay close to integration point |
| Split large changes into smaller PRs | Smaller diffs = fewer conflicts |
| Communicate with teammates | Avoid parallel edits to the same area |
| Enable `git rerere` | Auto-reapplies resolutions |

```bash
git config --global rerere.enabled true
# git will record your resolutions and reuse them
```

---

## Conflict Recovery Cheatsheet

| Situation | Command |
|---|---|
| See all conflicted files | `git diff --name-only --diff-filter=U` |
| See conflict markers in files | `grep -r "<<<<<<" .` |
| Accept ours for a file | `git checkout --ours <file> && git add <file>` |
| Accept theirs for a file | `git checkout --theirs <file> && git add <file>` |
| Cancel the entire operation | `git merge/rebase/cherry-pick --abort` |
| Continue after resolving | `git add <file> && git merge/rebase/cherry-pick --continue` |
| Check nothing is left to resolve | `git status` (should show no `both modified`) |

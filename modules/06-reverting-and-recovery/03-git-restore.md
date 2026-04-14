# Lesson 6.3: git restore

## Learning Objectives

By the end of this lesson you will be able to:
- Unstage files without losing working tree changes
- Discard working tree changes for specific files
- Restore a file to its state at any prior commit
- Understand when `git restore` is irreversible

---

## Prerequisites

- **Completed:** Lesson 6.2 — git reset

---

## 3.1 What Is `git restore`?

`git restore` is a targeted command for discarding changes in the working tree or staging area. Introduced in git 2.23, it provides a clearer, more explicit alternative to the overloaded `git checkout` command.

`git restore` does NOT move HEAD — it only operates on the working tree and/or staging area.

---

## 3.2 Unstaging Files

Remove a file from the staging area (move it back to working tree only):

```bash
git restore --staged src/auth.js      # unstage a specific file
git restore --staged .                # unstage everything
git restore --staged *.js             # unstage by glob
```

After this, the file is still modified in your working tree — just no longer staged for the next commit.

**Try it:**
```bash
cd ~/git-training-sandbox/ex06
echo "// test change" >> src/users.js
git add src/users.js
git status                            # shows: staged
git restore --staged src/users.js
git status                            # shows: modified but not staged
```

---

## 3.3 Discarding Working Tree Changes

Restore a file to its last committed state:

```bash
git restore src/auth.js               # discard changes to one file
git restore .                         # discard all working tree changes
git restore src/                      # discard changes in a directory
```

> **Key concept:** `git restore <file>` is **irreversible** for uncommitted changes. There is no undo for this — if the content was never committed, it is gone. Use with care.

**Try it:**
```bash
echo "debug line" >> src/users.js
git status                            # modified
git restore src/users.js
git status                            # clean
cat src/users.js                      # the debug line is gone
```

---

## 3.4 Restoring from a Specific Commit

Get a file's content from any point in history:

```bash
git restore --source=HEAD~3 src/auth.js     # restore to 3 commits ago
git restore --source=abc1234 src/auth.js    # restore from a specific commit
git restore --source=main src/auth.js       # restore from another branch
```

The file is restored in your working tree and is **NOT** automatically staged. Review with `git diff`, then stage and commit if desired.

**Try it:**
```bash
git log --oneline -5                       # find an older commit hash
OLD=$(git log --oneline -5 | tail -1 | awk '{print $1}')
git restore --source=$OLD src/users.js     # get the file as it was at that commit
git diff src/users.js                      # review the restored version
git restore src/users.js                   # revert the restore if you don't want it
```

---

## 3.5 Combined: Unstage and Discard

```bash
git restore --staged --worktree src/auth.js   # unstage AND discard working tree changes
```

---

## 3.6 Old Syntax (Still Works)

These pre-2.23 equivalents still function but are less explicit:

```bash
git checkout -- src/auth.js          # discard working tree changes (old)
git reset HEAD src/auth.js           # unstage (old)
```

Prefer `git restore` — it makes your intent clear and is harder to misuse.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| `git restore --staged` | Unstage a file (keep working tree change) |
| `git restore` | Discard working tree changes (irreversible for uncommitted work) |
| `git restore --source=<ref>` | Get a file's content from any commit |
| `--staged --worktree` | Unstage AND discard in one command |

---

## Further Reading

- [git restore](https://git-scm.com/docs/git-restore) — full reference
- [Undoing Things](https://git-scm.com/book/en/v2/Git-Basics-Undoing-Things) — git restore in context

---

**Previous:** [6.2 git reset](02-git-reset.md) | **Next:** [6.4 Reflog Recovery and Exercises](04-reflog-recovery.md)

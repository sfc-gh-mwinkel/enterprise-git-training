# Lesson 4.2: Interactive Rebase

## Learning Objectives

By the end of this lesson you will be able to:
- Open the interactive rebase editor and understand the todo file format
- Squash and fixup WIP commits into clean, logical commits
- Reword commit messages without changing content
- Reorder, drop, and split commits
- Use the autosquash workflow for ongoing fixup management

---

## Prerequisites

- **Completed:** Lesson 4.1 — Basic Rebase

---

## 2.1 What Is Interactive Rebase?

Interactive rebase (`git rebase -i`) opens an editor with a list of commits and lets you rewrite them before they are replayed. You can squash multiple commits into one, change message text, drop debug commits, reorder changes, or split a commit into multiple pieces.

```bash
git rebase -i HEAD~5           # interactively rebase the last 5 commits
git rebase -i <hash>           # rebase all commits after a specific commit
git rebase -i origin/main      # rebase all commits not yet pushed to origin
```

---

## 2.2 The Rebase Todo File

When you run `git rebase -i`, your editor opens with something like:

```
pick a1b2c3d feat: add login form
pick d4e5f6a fix: login validation
pick g7h8i9b WIP
pick j0k1l2m WIP: almost done
pick n3o4p5q fix typo

# Rebase 8b4a2f1..n3o4p5q onto 8b4a2f1 (5 commands)
#
# Commands:
# p, pick   = use commit as-is
# r, reword = use commit, but edit the commit message
# e, edit   = use commit, but stop to amend (add/remove files, split)
# s, squash = meld into previous commit, edit message
# f, fixup  = meld into previous commit, discard this message
# d, drop   = remove commit entirely
```

You edit this file, save it, and git executes the instructions top to bottom.

> **Key concept:** The commits are listed oldest-first (top of file = earliest commit). Changing the order of lines reorders the commits.

---

## 2.3 Commands Reference

| Command | Short | Effect |
|---------|-------|--------|
| `pick` | `p` | Use the commit unchanged |
| `reword` | `r` | Use the commit, but open editor for the message |
| `edit` | `e` | Pause at this commit to amend (add files, split, fix) |
| `squash` | `s` | Combine into previous commit; opens message editor |
| `fixup` | `f` | Combine into previous commit; silently discard this message |
| `drop` | `d` | Delete the commit entirely |

---

## 2.4 Squashing WIP Commits Before a PR

**Before** (messy branch history):
```
pick a1b2c3d feat: add login form
pick d4e5f6a WIP
pick g7h8i9b WIP: almost done
pick j0k1l2m fix typo in login form
```

**After editing the todo file:**
```
pick a1b2c3d feat: add login form
fixup d4e5f6a WIP
fixup g7h8i9b WIP: almost done
fixup j0k1l2m fix typo in login form
```

Result: one clean commit — `feat: add login form` — with all the changes combined.

**Try it:**
```bash
bash modules/04-rebasing/exercises/setup.sh
cd ~/git-training-sandbox/ex04

git switch feature/reporting
git log --oneline                        # see the 5 WIP commits
git rebase -i HEAD~5
# In the editor: change the 4 WIP commits from 'pick' to 'fixup'
# Leave the test commit as 'pick'
# Save and close
git log --oneline                        # should now be 2 clean commits
```

---

## 2.5 Rewording a Commit Message

```
reword d4e5f6a feat: add logn form      # fix typo in message
pick   g7h8i9b fix: login validation
```

Save and close the todo file. Git will open your editor again with just that commit's message for you to correct.

---

## 2.6 Splitting a Commit

To split one commit into two:

1. Mark it as `edit`:
   ```
   edit a1b2c3d feat: add login form and validation logic
   ```
2. Git stops at that commit. Unstage its changes:
   ```bash
   git reset HEAD~1              # unstage all changes back to working tree
   ```
3. Stage and commit the first logical unit:
   ```bash
   git add src/login.js
   git commit -m "feat: add login form"
   ```
4. Stage and commit the second:
   ```bash
   git add src/validation.js
   git commit -m "feat: add form validation logic"
   ```
5. Resume the rebase:
   ```bash
   git rebase --continue
   ```

---

## 2.7 Reordering and Dropping Commits

Just reorder or delete lines in the todo file:

```
pick g7h8i9b feat: add config module    # moved to first
pick a1b2c3d feat: add login form       # was first
drop n3o4p5q temp: debug logging        # removed entirely
```

> **Key concept:** Reordering commits can introduce conflicts if earlier commits depend on the changes from later ones. Git will pause and ask you to resolve them.

---

## 2.8 Autosquash Workflow

Create fixup commits at the point of writing them — not at review time:

```bash
git commit --fixup=a1b2c3d           # creates "fixup! feat: add login form" commit
git commit --squash=a1b2c3d          # creates "squash! feat: add login form" commit

git rebase -i --autosquash HEAD~5    # auto-arranges fixup!/squash! commits into the correct positions
```

This is especially useful in long-running feature branches — every time you fix a mistake, mark it with `--fixup` pointing to the original commit. Before opening the PR, run `rebase -i --autosquash` to clean everything up automatically.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| `git rebase -i HEAD~N` | Open the last N commits for interactive editing |
| `fixup` | Fold commit into previous, discarding its message |
| `squash` | Fold commit into previous, keeping/combining message |
| `reword` | Change the message, keep the changes |
| `drop` | Delete the commit entirely |
| `--autosquash` | Auto-arrange `fixup!` commits before the rebase |

---

## Further Reading

- [Rewriting History](https://git-scm.com/book/en/v2/Git-Tools-Rewriting-History) — interactive rebase in depth
- [git rebase -i](https://git-scm.com/docs/git-rebase#_interactive_mode) — interactive mode reference
- [Autosquash](https://git-scm.com/docs/git-rebase#Documentation/git-rebase.txt---autosquash) — `--fixup` and `--autosquash`

---

**Previous:** [4.1 Basic Rebase](01-basic-rebase.md) | **Next:** [4.3 Rebase vs Merge](03-rebase-vs-merge.md)

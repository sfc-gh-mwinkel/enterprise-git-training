# Lesson 8.1: Stash

## Learning Objectives

By the end of this lesson you will be able to:
- Save and restore in-progress work with `git stash`
- Use descriptive stash messages to keep stashes organized
- Include untracked files in a stash
- Create a branch from a stash to avoid conflicts

---

## Prerequisites

- **Completed:** Module 07 — Enterprise Branch Strategies

---

## 1.1 What Is `git stash`?

`git stash` saves your current working tree changes (staged and unstaged) to a temporary stack so you can switch contexts without committing unfinished work. Think of it as a clipboard for in-progress changes.

> **Key concept:** Stash is local — it is never pushed to remotes. It is a personal, per-machine clipboard. Use it for short interruptions, not as a long-term storage mechanism.

---

## 1.2 Basic Usage

```bash
git stash                              # save working tree changes
git stash push -m "WIP: auth feature"  # save with a description (recommended)
git stash push src/auth.js             # stash only specific files

git stash list                         # show all stashed changesets
git stash show                         # summary of most recent stash
git stash show stash@{2}               # show a specific stash
git stash show -p                      # full diff of most recent stash

git stash pop                          # apply most recent stash AND remove from list
git stash apply                        # apply most recent stash but KEEP it in list
git stash apply stash@{2}              # apply a specific stash

git stash drop stash@{0}               # delete a specific stash
git stash clear                        # delete ALL stashes (irreversible)
```

**Try it:**
```bash
cd ~/git-training-sandbox/sandbox-workspace
echo "// WIP" >> src/app.js
git status                             # modified
git stash push -m "WIP: scratch change"
git status                             # clean
git stash list                         # see your stash
git stash pop                          # restore
git status                             # modified again
git restore src/app.js                 # clean up
```

---

## 1.3 Including Untracked Files

By default `git stash` only saves tracked files:

```bash
git stash push --include-untracked    # also stash new, untracked files
git stash push -u                     # shorthand
git stash push --all                  # include untracked AND ignored files
```

---

## 1.4 Creating a Branch from a Stash

If a stash is hard to apply because the branch has diverged since the stash was created:

```bash
git stash branch feature/wip-work stash@{0}
# Creates a new branch at the commit where the stash was saved,
# applies the stash, then drops it
```

---

## 1.5 Practical Workflow

A P1 bug is reported while you're mid-feature:

```bash
# 1. Save current work
git stash push -m "WIP: feature/reporting — halfway through filter logic"

# 2. Switch to fix the bug
git switch main
git switch -c hotfix/null-pointer
git commit -m "fix: null pointer in payment"
git switch main
git merge --no-ff hotfix/null-pointer
git branch -d hotfix/null-pointer

# 3. Return to your feature
git switch feature/reporting
git stash pop

# 4. Continue where you left off
```

---

## 1.6 Stash Best Practices

- Use descriptive messages (`git stash push -m "..."`) — `stash@{3}` is meaningless a week later
- Don't let stashes accumulate — apply or drop them regularly
- For longer periods, prefer a `WIP` commit: `git commit --allow-empty -m "WIP: do not merge"` — it shows up in `git log` and is harder to forget
- Stash is LOCAL and never pushed to remotes

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| `git stash push -m "..."` | Save work with a description |
| `git stash pop` | Restore and remove most recent stash |
| `git stash apply` | Restore but keep in the stash list |
| `-u` / `--include-untracked` | Include new untracked files in the stash |
| `git stash branch` | Create a branch from a stash to avoid conflicts |

---

## Further Reading

- [git stash](https://git-scm.com/docs/git-stash) — full reference
- [Stashing and Cleaning](https://git-scm.com/book/en/v2/Git-Tools-Stashing-and-Cleaning) — in-depth guide

---

**Previous:** [Module 07](../07-enterprise-branch-strategies/06-hotfix-workflow.md) | **Next:** [8.2 Tags and Releases](02-tags-and-releases.md)

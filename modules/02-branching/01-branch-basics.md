# Lesson 2.1: Branch Basics

## Learning Objectives

By the end of this lesson you will be able to:
- Explain what a branch is internally (a file containing a commit hash)
- Create, switch between, rename, and delete branches
- List local and remote branches and filter by merge status
- Read the branch graph output from `git log`
- Apply consistent branch naming conventions

---

## Prerequisites

- **Completed:** Module 01 — Foundations
- Sandbox initialized (`bash scripts/init-training.sh`)

---

## 1.1 What Is a Branch?

A branch is not a copy of your code. It is a single file in `.git/refs/heads/` containing one thing: a 40-character commit hash. When you commit on a branch, git updates that file to point to the new commit. `HEAD` is another pointer — it tells git which branch you are currently on.

```
After git init:

main ---------> [commit A]
                    ^
                  HEAD

After git switch -c feature:

main ---------> [commit A]
feature ------> [commit A]     ← same commit
                    ^
                  HEAD (now on feature)

After committing on feature:

main ---------> [commit A]
feature ------> [commit B] --> [commit A]
                    ^
                  HEAD
```

> **Key concept:** Creating a branch takes microseconds and uses ~41 bytes of disk. Branches are essentially free. Use them aggressively.

---

## 1.2 Creating and Switching Branches

```bash
git branch feature/login             # create branch at current HEAD (don't switch)
git branch feature/login abc1234     # create branch at a specific commit

git switch -c feature/login          # create AND switch (preferred modern syntax)
git checkout -b feature/login        # older syntax — same effect

git switch feature/login             # switch to an existing branch
git switch -                         # switch back to the previous branch
git switch main                      # switch to main
```

> **Key concept:** Use `git switch` (introduced in git 2.23). The older `git checkout` command does too many different things (switch branches, restore files, detach HEAD) which makes it confusing. `git switch` only switches branches.

**Try it:**
```bash
cd ~/git-training-sandbox/sandbox-workspace
git branch -v                          # see current branches
git switch -c feature/practice
git branch -v                          # see the new branch
git switch main                        # go back to main
git switch -                           # toggle back to practice
git switch main                        # back to main
```

---

## 1.3 Listing Branches

```bash
git branch                           # local branches (* = current)
git branch -v                        # local branches with last commit hash + message
git branch -a                        # local + remote-tracking branches
git branch -r                        # remote-tracking branches only
git branch --merged main             # branches already merged into main (safe to delete)
git branch --no-merged main          # branches NOT yet merged into main
```

**Try it:**
```bash
git branch -a                        # what branches exist?
git branch --merged main             # which feature branches can be cleaned up?
```

---

## 1.4 Renaming and Deleting Branches

```bash
git branch -m old-name new-name      # rename a branch
git branch -m new-name               # rename the current branch

git branch -d feature/login          # delete (safe — fails if branch not merged)
git branch -D feature/login          # force delete (even if unmerged)
```

`-d` protects you from accidentally deleting unmerged work. Use `-D` only when you are certain the work is either merged elsewhere or intentionally abandoned.

**Try it:**
```bash
git branch -d feature/practice       # delete the branch you created in 1.2
git branch                           # confirm it's gone
```

---

## 1.5 Reading the Branch Graph

```bash
git log --oneline --graph --all --decorate
```

Example output:
```
* f3a2b1c (HEAD -> feature/auth) test: add auth tests
* d1e5c9a feat: add auth module
| * 8b4a2f1 (main) docs: add CHANGELOG
|/
* 3c7d1e2 feat: add Router class
* 2a1b5f3 refactor: use config module
```

Reading the graph:
- `*` is a commit
- `|` and `/` show the branch lines
- Text in `()` shows branch/tag labels
- `HEAD ->` shows where you currently are

**Try it:**
```bash
git log --oneline --graph --all --decorate    # visualize the training sandbox history
```

---

## 1.6 Branch Naming Conventions

Enterprise teams use a prefix/namespace convention. This allows CI/CD rules, branch protection, and tooling to treat branches differently by type:

| Prefix | Purpose |
|--------|---------|
| `feature/` | New functionality |
| `fix/` or `bugfix/` | Bug fixes (not emergencies) |
| `hotfix/` | Emergency production fixes |
| `release/` | Release preparation branches |
| `chore/` | Non-functional changes (deps, CI config) |
| `docs/` | Documentation only |
| `experiment/` | Exploratory, throwaway work |

Including the ticket number makes branches traceable:
```
feature/JIRA-1234-user-auth
fix/JIRA-5678-token-expiry
hotfix/v2.1.1-null-pointer
release/v3.0.0
```

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Branch = file with a hash | Creating a branch is nearly free — use them aggressively |
| `git switch -c` | Create and switch to a new branch in one command |
| `git branch --merged` | Find branches safe to delete |
| `-d` vs `-D` | Safe delete vs force delete — prefer `-d` |
| Branch naming | Prefix conventions (`feature/`, `hotfix/`, etc.) enable tooling and clarity |

---

## Further Reading

- [Git Branching - Branches in a Nutshell](https://git-scm.com/book/en/v2/Git-Branching-Branches-in-a-Nutshell) — how branches work internally
- [git branch](https://git-scm.com/docs/git-branch) — full reference
- [git switch](https://git-scm.com/docs/git-switch) — modern branch switching

---

**Previous:** [Module 01](../01-foundations/04-config-and-aliases.md) | **Next:** [2.2 Remote Branches](02-remote-branches.md)

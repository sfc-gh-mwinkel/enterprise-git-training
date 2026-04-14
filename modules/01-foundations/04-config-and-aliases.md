# Lesson 1.4: Config, Aliases, and Module Exercises

## Learning Objectives

By the end of this lesson you will be able to:
- Set up global git configuration for a new machine
- Create aliases for frequently used commands
- Configure a `.gitignore` to exclude files from tracking
- Complete the Module 01 hands-on exercises

---

## Prerequisites

- **Completed:** Lessons 1.1–1.3

---

## 4.1 Configuration Levels

Git has three configuration levels, each overriding the one above:

| Level | File | Scope |
|-------|------|-------|
| `--system` | `/etc/gitconfig` | All users on the machine |
| `--global` | `~/.gitconfig` | Your user account (most settings go here) |
| `--local` | `.git/config` | This repository only (the default) |

```bash
git config --list                     # all config values currently in effect
git config --list --show-origin       # shows which file each setting comes from
git config user.name                  # read a single value
git config --global user.email        # read from a specific level
```

---

## 4.2 Essential Setup

Run these once when setting up a new machine:

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"

git config --global core.editor "code --wait"   # VS Code
git config --global core.editor "vim"            # or vim
git config --global core.editor "nano"           # or nano (simpler)

git config --global init.defaultBranch main      # default branch name

git config --global pull.rebase false            # merge on pull (safe default for beginners)
git config --global pull.rebase true             # rebase on pull (cleaner history, more advanced)

git config --global push.default current         # push current branch to same-named remote branch
```

> **Key concept:** `user.name` and `user.email` are embedded in every commit you make. Set them correctly before your first commit on any machine — they cannot be changed in commits already pushed.

**Try it:**
```bash
git config --global user.name "Your Name"
git config --global user.email "you@company.com"
git config --list --show-origin | grep user    # confirm the settings
```

---

## 4.3 Aliases

Aliases create shorthand commands. They eliminate repetitive typing and let you define powerful one-liners.

```bash
git config --global alias.st status
git config --global alias.co checkout
git config --global alias.br branch
git config --global alias.lg "log --oneline --graph --all --decorate"
git config --global alias.last "log -1 HEAD --stat"
git config --global alias.unstage "restore --staged"
git config --global alias.undo "reset --soft HEAD~1"
```

Or edit `~/.gitconfig` directly:

```ini
[alias]
    st = status
    co = checkout
    br = branch
    lg = log --oneline --graph --all --decorate
    last = log -1 HEAD --stat
    unstage = restore --staged
    undo = reset --soft HEAD~1
    wip = "!git add -A && git commit -m 'WIP'"
    conflicts = diff --name-only --diff-filter=U
```

Aliases prefixed with `!` run shell commands:

```bash
git config --global alias.root "!pwd"          # print repo root
git config --global alias.aliases "!git config --list | grep alias"
```

**Try it:**
```bash
git config --global alias.lg "log --oneline --graph --all --decorate"
git lg                                          # test your new alias
```

---

## 4.4 `.gitignore`

The `.gitignore` file tells git which files to never track. Create one in your repo root:

```gitignore
# Dependencies
node_modules/
vendor/

# Build output
dist/
build/
*.class

# Environment and secrets
.env
.env.local
*.env.*

# OS/editor generated files
.DS_Store
.idea/
*.swp
*~

# Logs
*.log
logs/
```

**Scoping rules:**
- A `.gitignore` in any directory applies to that directory and all subdirectories
- More specific rules override broader ones
- A global ignore file: `git config --global core.excludesFile ~/.gitignore_global`

**Untracking already-committed files:**
```bash
echo "node_modules/" >> .gitignore
git rm -r --cached node_modules/    # remove from git's index (keeps files on disk)
git commit -m "chore: stop tracking node_modules"
```

> **Key concept:** `.gitignore` only prevents *new* files from being tracked. Files already committed must be explicitly removed with `git rm --cached` before the ignore rule takes effect.

---

## 4.5 Module 01 Exercises

### Setup

```bash
bash modules/01-foundations/exercises/setup.sh
cd ~/git-training-sandbox/ex01
```

This creates a small project with one initial commit and three untracked files:
- `README.md` — untracked, ready to be staged and committed
- `app.js` — **already tracked** and modified; has TODO comment lines (not ready to commit) and a new `stop()` function (ready to commit) — practice `git add -p`
- `utils.js` — untracked, ready to commit
- `tests/app.test.js` — untracked, test file

---

### Task 1 — Configure Your Identity

Configure your name and email for this repository:
```bash
git config user.name "Your Name"
git config user.email "you@example.com"
git config --list --local | grep user
```

---

### Task 2 — Make Your First Commit

Stage and commit only the README:
```bash
git add README.md
git status                             # confirm only README is staged
git commit -m "docs: add project README"
git log --oneline                      # verify the commit
```

---

### Task 3 — Use Interactive Staging

`app.js` is a tracked file that has been modified. It has **two separate sections** of changes:
- A block of TODO comment lines near the top — not ready to commit yet
- A new `stop()` function near the bottom — complete and ready to commit

Use `git add -p` to stage **only** the `stop()` function:

```bash
git add -p app.js
```

At each hunk prompt:
- Type `n` to skip the TODO comment hunk (leaves it unstaged)
- Type `y` to stage the `stop()` function hunk
- Type `s` to split a hunk if real code and TODO lines appear in the same hunk

After staging:
```bash
git diff                               # working tree: only TODO lines remain
git diff --staged                      # staged: only the stop() function
git commit -m "feat: add stop function"
```

---

### Task 4 — Commit Remaining Files

```bash
git add utils.js
git commit -m "feat: add formatting and slugify utilities"
git add tests/
git commit -m "test: add initial test suite"
git log --oneline                      # should show 4 commits
```

---

### Task 5 — Amend a Commit

Oops — the last commit message has a typo or needs more detail. Fix it:
```bash
git commit --amend -m "test: add app and utils test suite"
git log --oneline                      # confirm the updated message
```

---

### Task 6 — Set Up a Useful Alias

```bash
git config --global alias.lg "log --oneline --graph --all --decorate"
git lg                                 # test it — see your 4 commits
```

---

### Success Criteria

- [ ] `git log --oneline` shows exactly 5 commits (1 initial setup + 4 exercise commits)
- [ ] No commit message contains "TODO" as a subject
- [ ] `git diff --staged` is empty (nothing left staged)
- [ ] `git diff` shows only the TODO comment lines in `app.js` (intentionally left unstaged)
- [ ] `git lg` works as an alias

### Solution

See [`exercises/solution.sh`](exercises/solution.sh) for the scripted equivalent.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| `--global` config | Set once for your machine; applies to all repos |
| `git config --list --show-origin` | Audit all active config with source files |
| Aliases | Shorten any command; prefix with `!` for shell commands |
| `.gitignore` | Prevent files from ever being tracked |
| `git rm --cached` | Untrack already-committed files without deleting them |

---

## Further Reading

- [First-Time Git Setup](https://git-scm.com/book/en/v2/Getting-Started-First-Time-Git-Setup) — essential global config
- [Git Aliases](https://git-scm.com/book/en/v2/Git-Basics-Git-Aliases) — alias documentation
- [gitignore patterns](https://git-scm.com/docs/gitignore) — complete pattern reference

---

**Previous:** [1.3 Viewing History](03-viewing-history.md) | **Next:** [Module 02 — Branching](../02-branching/01-branch-basics.md)

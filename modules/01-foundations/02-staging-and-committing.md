# Lesson 1.2: Staging and Committing

## Learning Objectives

By the end of this lesson you will be able to:
- Explain the three areas of git: working tree, staging area, repository
- Stage individual files, directories, and interactive hunks
- Write well-structured commit messages
- Amend the most recent commit
- Unstage files and discard working tree changes

---

## Prerequisites

- **Completed:** Lesson 1.1 — Repository Setup
- A git repo to practice in (run `bash scripts/init-training.sh` if needed)

---

## 2.1 The Three Areas

Understanding these three areas is the foundation of everything in git:

```
Working Tree   --[git add]-->   Staging Area   --[git commit]-->   Repository
(your files)                    (the index)                        (.git/objects/)
```

| Area | What It Is |
|------|-----------|
| **Working Tree** | The actual files on disk that you edit |
| **Staging Area** (index) | A preparation zone — you choose what goes into the next commit |
| **Repository** | The permanent, compressed commit history inside `.git/` |

> **Key concept:** The staging area is what makes git powerful. You can have 10 files changed in your working tree, and commit only the 3 that are logically related — keeping your history clean and meaningful.

---

## 2.2 Staging with `git add`

```bash
git add <file>               # stage a specific file
git add .                    # stage all changes in current directory (recursive)
git add src/                 # stage all changes in a directory
git add *.js                 # stage by glob
git add -u                   # stage only tracked files (excludes new untracked files)
git add -p                   # interactive: stage individual hunks (highly recommended)
```

### Interactive Staging — `git add -p`

`git add -p` breaks your changes into hunks and asks what to do with each:

```
Stage this hunk [y,n,q,a,d,s,e,?]?
```

| Key | Action |
|-----|--------|
| `y` | Stage this hunk |
| `n` | Skip this hunk |
| `q` | Quit — don't stage this or remaining hunks |
| `a` | Stage this and all remaining hunks in the file |
| `s` | Split into smaller hunks |
| `e` | Manually edit the hunk |

> **Key concept:** `git add -p` is one of the most powerful git features. It lets you make multiple logically separate changes to a file and commit them as separate commits — producing a clean, reviewable history.

**Try it:**
```bash
cd ~/git-training-sandbox/ex01    # run setup.sh first if needed
git add -p app.js                 # practice staging individual hunks from app.js
```

---

## 2.3 Committing

```bash
git commit -m "feat: add user authentication"   # commit with inline message
git commit                                        # opens editor for multi-line message
git commit -a -m "fix: update config"            # stage all tracked changes and commit
git commit --allow-empty -m "trigger CI"         # commit with no changes
```

### Commit Message Convention

Most teams follow [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<optional scope>): <short description>

<optional longer body explaining WHY, not WHAT>

<optional footer: BREAKING CHANGE, closes #123>
```

Common types: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `style`, `perf`, `ci`

Examples:
```
feat: add password reset flow
fix(auth): handle expired token edge case
refactor: extract validation logic to shared module
docs: update API reference for /users endpoint
chore: upgrade dependencies to latest patch versions
```

A good commit message completes the sentence: *"If applied, this commit will..."*

> **Key concept:** Commit messages are communication to your teammates (and your future self). The subject line should say WHAT changed; the body should explain WHY. Most developers regret terse commit messages — nobody ever regrets good ones.

**Try it:**
```bash
cd ~/git-training-sandbox/ex01
git add README.md
git commit -m "docs: add project README"
git add app.js
git commit -m "feat: add application entry point"
git log --oneline               # see your two commits
```

---

## 2.4 Fixing the Last Commit

If you need to change the most recent commit (before pushing):

```bash
git commit --amend                       # edit message and/or add staged changes
git commit --amend -m "corrected msg"    # replace message only
git commit --amend --no-edit             # keep message, add staged changes to it
```

Use case: you just committed and realized you forgot to include a file, or there's a typo in the message.

```bash
git add forgotten-file.js
git commit --amend --no-edit    # add the file to the last commit without changing the message
```

> **Key concept:** `--amend` rewrites the commit — it creates a new commit object with a new hash. Never amend commits that have already been pushed to a shared branch.

---

## 2.5 Unstaging and Discarding Changes

```bash
git restore --staged <file>     # remove from staging, keep working tree change
git restore --staged .          # unstage everything

git restore <file>              # discard changes in working tree (IRREVERSIBLE)
git restore .                   # discard all working tree changes (IRREVERSIBLE)
```

Check what will actually be committed before committing:

```bash
git diff                        # working tree vs staging area (unstaged changes)
git diff --staged               # staging area vs last commit (what git commit will include)
git status                      # overview of all three areas
```

**Try it:**
```bash
echo "debug line" >> app.js
git add app.js
git diff --staged               # see what's staged
git restore --staged app.js     # unstage it
git diff                        # it's still in your working tree
git restore app.js              # discard the working tree change
git diff                        # clean
```

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Working tree | Files on disk that you edit directly |
| Staging area | Preparation zone — selectively add changes before committing |
| `git add -p` | Stage individual hunks for precise, clean commits |
| Conventional Commits | Standard commit message format teams can rely on |
| `git commit --amend` | Fix the last commit before pushing |
| `git restore --staged` | Remove a file from staging without losing your changes |
| `git restore` | Discard working tree changes (irreversible without reflog) |

---

## Further Reading

- [Recording Changes to the Repository](https://git-scm.com/book/en/v2/Git-Basics-Recording-Changes-to-the-Repository) — staging and committing in depth
- [Conventional Commits spec](https://www.conventionalcommits.org/en/v1.0.0/) — full commit message specification
- [Interactive Staging](https://git-scm.com/book/en/v2/Git-Tools-Interactive-Staging) — `git add -p` guide

---

**Previous:** [1.1 Repository Setup](01-repo-setup.md) | **Next:** [1.3 Viewing History](03-viewing-history.md)

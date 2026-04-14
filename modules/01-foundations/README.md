# Module 01 — Foundations

**Estimated time:** 1-2 hours
**Prerequisites:** Git installed (`git --version` >= 2.30), terminal familiarity

---

## What You Will Learn

- How git tracks files and history
- The three areas: working tree, staging area (index), and repository
- How to make clean, meaningful commits
- How to read commit history effectively
- How to configure git for your workflow

---

## Lessons

1. [Repository Setup](01-repo-setup.md) — `git init`, `git clone`, remotes
2. [Staging and Committing](02-staging-and-committing.md) — `git add`, `git commit`, amend
3. [Viewing History](03-viewing-history.md) — `git log`, `git diff`, `git show`, `git blame`
4. [Config and Aliases](04-config-and-aliases.md) — global config, useful aliases

---

## Exercise

[Exercise README](exercises/README.md)

**Setup:**
```bash
bash modules/01-foundations/exercises/setup.sh
```

---

## Key Concepts

### The Three Areas

```
Working Tree  -->  Staging Area (Index)  -->  Repository (.git)
  (edit files)      (git add)                  (git commit)
```

- **Working tree** — your filesystem; files as you see them
- **Staging area** — a snapshot being prepared for the next commit
- **Repository** — the complete history stored in `.git/`

### Commit Graph

Every commit stores:
- A pointer to a tree (snapshot of files)
- A pointer to its parent commit(s)
- Author, committer, timestamp, message

This forms a directed acyclic graph (DAG) — the foundation of all git operations.

# Lesson 1.1: Repository Setup

## Learning Objectives

By the end of this lesson you will be able to:
- Initialize a new git repository from scratch
- Clone an existing repository with appropriate options
- Understand how git stores data in the `.git/` directory
- Add, rename, and remove remotes
- Read git status output

---

## Prerequisites

- git installed (`git --version`)
- This repository cloned locally

**Catch up:** If you need the sandbox environment for hands-on practice:
```bash
bash scripts/init-training.sh
```

---

## 1.1 What Is a Git Repository?

A git repository is a directory tracked by git. Everything git knows about your project — every commit, every file version, every branch — lives inside a single hidden folder: `.git/`.

```
my-project/
├── .git/              ← the entire repository database
│   ├── config         ← repo-level git configuration
│   ├── HEAD           ← pointer to current branch
│   ├── index          ← the staging area (binary)
│   ├── objects/       ← all git objects (commits, files, trees, tags)
│   └── refs/
│       ├── heads/     ← local branch pointers
│       └── remotes/   ← remote-tracking branch pointers
├── src/
└── README.md
```

You rarely touch `.git/` directly. The exception is hooks (`.git/hooks/`), covered in Module 08.

> **Key concept:** Git is a content-addressable file system. Every object (commit, file snapshot, directory tree) is stored by the SHA-1 hash of its contents. Two identical files will always have the same hash, regardless of their name or location.

---

## 1.2 Initializing a Repository

Create a new repository in the current directory:

```bash
git init                    # initialize in current directory
git init my-project         # create a new directory and initialize it
git init -b main            # set the default branch name to main
```

This creates the `.git/` directory. Nothing is tracked yet — you have an empty repository.

**Try it:**
```bash
mkdir ~/practice-repo && cd ~/practice-repo
git init -b main
ls -la                      # see the .git/ directory
git status                  # shows "No commits yet"
```

> **Key concept:** `git init` only creates the local repository. Nothing is connected to a remote server until you explicitly add one.

---

## 1.3 Cloning a Repository

Download an existing repository and all its history:

```bash
git clone https://github.com/org/repo.git
git clone https://github.com/org/repo.git my-local-name   # custom directory name
git clone --depth 1 https://github.com/org/repo.git       # shallow clone (latest commit only)
git clone --branch develop https://github.com/org/repo.git  # clone and check out a specific branch
```

Cloning automatically:
- Downloads the full commit history
- Creates a remote named `origin` pointing to the cloned URL
- Sets up local `main` (or default branch) to track `origin/main`

**Try it:**
```bash
cd ~/git-training-sandbox
git clone sandbox-origin.git clone-practice
cd clone-practice
git log --oneline           # see the existing history
git remote -v               # see the origin remote
```

---

## 1.4 Working with Remotes

A remote is a named reference to another repository (usually on a server). The name `origin` is a convention — you can have as many remotes as needed.

```bash
git remote -v                          # list all remotes with URLs
git remote add origin <url>            # add a remote named 'origin'
git remote rename origin upstream      # rename a remote
git remote remove origin               # delete a remote reference
git remote set-url origin <new-url>    # change a remote's URL
```

Teams often use multiple remotes:
- `origin` — your fork or personal copy
- `upstream` — the authoritative team repository

**Try it:**
```bash
git remote -v                          # what remotes exist?
git remote add upstream https://github.com/example/repo.git
git remote -v                          # now you see two remotes
git remote remove upstream             # clean up
```

> **Key concept:** Remotes are just bookmarks to URLs. Adding a remote does not download anything — you need `git fetch` or `git pull` for that.

---

## 1.5 Reading `git status`

`git status` is the most frequently used git command. Run it constantly.

```bash
git status          # full output
git status -s       # short format
```

Short format status codes:

| Code | Meaning |
|------|---------|
| `??` | Untracked file (git doesn't know about it) |
| `A ` | Added to staging (new file staged) |
| `M ` | Modified |
| `D ` | Deleted |
| `R ` | Renamed |
| `MM` | Modified in staging AND modified again in working tree |

**Try it:**
```bash
cd ~/git-training-sandbox/sandbox-workspace
echo "test" > new-file.txt
git status                  # see: "Untracked files: new-file.txt"
git status -s               # see: "?? new-file.txt"
rm new-file.txt             # clean up
```

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| `.git/` directory | Stores the entire repository — commits, history, branches, config |
| `git init` | Creates a new repository in the current directory |
| `git clone` | Downloads a repository and its full history |
| Remotes | Named references to other repository URLs |
| `origin` | The conventional name for the primary remote |
| `git status` | Shows the current state of your working tree and staging area |

---

## Further Reading

- [Git Internals - Git Objects](https://git-scm.com/book/en/v2/Git-Internals-Git-Objects) — how git stores data
- [Getting a Git Repository](https://git-scm.com/book/en/v2/Git-Basics-Getting-a-Git-Repository) — init and clone in depth
- [Working with Remotes](https://git-scm.com/book/en/v2/Git-Basics-Working-with-Remotes) — remote management

---

**Next:** [1.2 Staging and Committing](02-staging-and-committing.md)

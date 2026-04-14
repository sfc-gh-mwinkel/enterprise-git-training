# Lesson 8.3: Submodules

## Learning Objectives

By the end of this lesson you will be able to:
- Explain what a submodule is and when to use one
- Add, clone, update, and remove submodules
- Navigate the common pitfalls of working with submodules
- Identify alternatives to submodules

---

## Prerequisites

- **Completed:** Lesson 8.2 — Tags and Releases

---

## 3.1 What Are Submodules?

A git submodule is a reference to a specific commit in another git repository, embedded inside your repository. The outer repository (the "superproject") tracks:

- The path where the submodule is checked out
- The URL of the submodule's repository
- The exact commit hash of the submodule (not a branch)

**Use submodules when:**
- Sharing libraries consumed by multiple projects
- Pinning to a specific commit of a third-party dependency
- Embedding a project with its own independent versioning

> **Key concept:** A submodule stores a pointer to a specific commit — not a branch. When you update the submodule pointer, you are explicitly choosing a new commit, not tracking a moving branch. This makes submodule updates a deliberate, reviewable action.

---

## 3.2 Adding a Submodule

```bash
git submodule add https://github.com/org/shared-lib.git libs/shared-lib
# Creates: libs/shared-lib/ (checked out at the latest commit)
# Creates/updates: .gitmodules
# Stages: libs/shared-lib (as a gitlink) and .gitmodules

git commit -m "chore: add shared-lib submodule"
```

The `.gitmodules` file:
```ini
[submodule "libs/shared-lib"]
    path = libs/shared-lib
    url = https://github.com/org/shared-lib.git
    branch = main
```

---

## 3.3 Cloning a Repository with Submodules

```bash
git clone --recurse-submodules https://github.com/org/project.git
# OR (if already cloned without submodules):
git submodule update --init --recursive
```

**Try it:**
```bash
# If you cloned without the flag:
ls libs/shared-lib/           # empty directory
git submodule update --init --recursive
ls libs/shared-lib/           # now populated
```

---

## 3.4 Updating Submodules

```bash
git submodule update                          # check out the pinned commits
git submodule update --remote libs/shared-lib # update to the remote's latest commit

# After updating, commit the new pointer:
git add libs/shared-lib
git commit -m "chore: update shared-lib to latest commit"
```

---

## 3.5 Useful Submodule Commands

```bash
git submodule status                 # show current commit for each submodule
git submodule foreach git pull       # run a command in every submodule
git submodule foreach git status
git pull --recurse-submodules        # pull and update all submodules
```

---

## 3.6 Removing a Submodule

```bash
git submodule deinit libs/shared-lib
git rm libs/shared-lib
rm -rf .git/modules/libs/shared-lib
git commit -m "chore: remove shared-lib submodule"
```

---

## 3.7 Alternatives to Submodules

Submodules are powerful but have a steep learning curve. Consider alternatives:

| Alternative | When to Use |
|-------------|-------------|
| **Package managers** (npm, pip, Cargo) | Versioned dependencies — strongly preferred |
| **git subtree** | Embed subproject history directly — no `.gitmodules` needed |
| **Monorepo tools** (Nx, Turborepo, Bazel) | Large teams with many packages |

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Submodule pointer | Tracks a specific commit, not a branch |
| `--recurse-submodules` | Required when cloning or pulling repos with submodules |
| Update workflow | `update --remote` → `git add` submodule → commit |
| Removal | `deinit` + `git rm` + delete `.git/modules/...` |

---

## Further Reading

- [Submodules](https://git-scm.com/book/en/v2/Git-Tools-Submodules) — comprehensive guide
- [git submodule](https://git-scm.com/docs/git-submodule) — full reference

---

**Previous:** [8.2 Tags and Releases](02-tags-and-releases.md) | **Next:** [8.4 Git Hooks](04-git-hooks.md)

# Module 02 — Branching

**Estimated time:** 1 hour
**Prerequisites:** Module 01

---

## What You Will Learn

- How branches work internally (they are just pointers to commits)
- Creating, switching, listing, and deleting branches
- The relationship between local and remote branches
- Tracking branches and what "upstream" means
- Fetching vs pulling

---

## Lessons

1. [Branch Basics](01-branch-basics.md) — create, switch, delete
2. [Remote Branches](02-remote-branches.md) — push, fetch, pull
3. [Tracking Branches](03-tracking-branches.md) — upstream, tracking, `branch -vv`

---

## Exercise

[Exercise README](exercises/README.md)

**Setup:**
```bash
bash modules/02-branching/exercises/setup.sh
```

---

## Key Concepts

### What is a Branch?

A branch is simply a file in `.git/refs/heads/` containing a 40-character commit hash. When you commit on a branch, git updates that file to point to the new commit. HEAD is another pointer — it tells git which branch you are on.

```
main ---------> [commit C]
                    ^
                  HEAD
```

After `git switch -c feature`:
```
main ---------> [commit C]
                    ^
feature ---------> [commit C]
                    ^
                  HEAD (now on feature)
```

After a commit on feature:
```
main ---------> [commit C]
feature -----> [commit D] --> [commit C]
                    ^
                  HEAD
```

Branches are cheap — creating one takes microseconds and uses ~41 bytes of disk.

# Lesson 2.2: Remote Branches

## Learning Objectives

By the end of this lesson you will be able to:
- Explain the difference between remote-tracking branches and local branches
- Fetch remote changes without modifying your local work
- Push local branches to a remote and set up tracking
- Pull changes using both merge and rebase strategies
- Delete remote branches and clean up stale remote-tracking refs

---

## Prerequisites

- **Completed:** Lesson 2.1 — Branch Basics
- Sandbox initialized (`bash scripts/init-training.sh`)

---

## 2.1 Remote-Tracking Branches

When you clone a repository, git creates **remote-tracking branches** — read-only snapshots of the state of each branch on the remote at the time you last communicated with it:

```bash
git branch -r
# origin/main
# origin/feature/auth
# origin/HEAD -> origin/main
```

These live under `refs/remotes/<remote>/` and update when you fetch or pull. You cannot commit directly to them — they are just cached views of the remote's state.

> **Key concept:** Remote-tracking branches (like `origin/main`) are local references. They only update when you explicitly communicate with the remote via `git fetch`, `git pull`, or `git push`. They may be stale if a teammate has pushed since your last fetch.

---

## 2.2 Fetching with `git fetch`

Downloads new commits and refs from the remote **without** touching your working tree or local branches:

```bash
git fetch                            # fetch from origin (all branches)
git fetch origin                     # explicit remote name
git fetch origin main                # fetch only the main branch
git fetch --all                      # fetch from all remotes
git fetch --prune                    # also remove stale remote-tracking branches
```

After fetching, inspect what changed before integrating:
```bash
git log origin/main..main            # commits in your main not yet in origin/main
git log main..origin/main            # commits in origin/main not yet in your main
git diff main origin/main            # diff between local and remote main
```

**Try it:**
```bash
cd ~/git-training-sandbox/sandbox-workspace
git fetch origin
git log --oneline --graph --all --decorate    # see remote-tracking branches
git log main..origin/main --oneline           # anything new on the remote?
```

---

## 2.3 Pushing with `git push`

Send your local commits to the remote:

```bash
git push                             # push current branch to its tracked remote branch
git push origin feature/auth         # push a specific branch
git push -u origin feature/auth      # push AND set up tracking (first time)
git push origin --delete feature/auth  # delete a remote branch
git push --tags                      # push all tags
git push origin v1.2.3               # push a specific tag
```

> **Key concept:** `-u` (or `--set-upstream`) sets up the tracking relationship. After running `git push -u origin feature/auth`, you can just type `git push` from that branch — git knows where to push.

### Force Push — Handle with Extreme Care

```bash
git push --force                     # DANGEROUS: overwrites remote history
git push --force-with-lease          # SAFER: fails if remote has commits you haven't seen
```

**Never force push to shared branches** (`main`, `develop`, `release/*`). Only force push to your own feature branches, and only after an intentional history rewrite (e.g., interactive rebase). Always use `--force-with-lease` over `--force`.

**Try it:**
```bash
git switch -c feature/push-demo
echo "// demo" >> src/app.js
git add src/app.js && git commit -m "chore: push demo"
git push -u origin feature/push-demo
git branch -vv                        # see the tracking relationship
git push origin --delete feature/push-demo   # clean up
git fetch --prune                             # remove stale remote ref
```

---

## 2.4 Pulling with `git pull`

Fetch + integrate in one command:

```bash
git pull                             # fetch + merge (default)
git pull --rebase                    # fetch + rebase (cleaner history)
git pull origin main                 # explicit remote and branch
```

`git pull --rebase` replays your local commits on top of the fetched commits instead of creating a merge commit. Many teams configure this as the default:

```bash
git config --global pull.rebase true
```

> **Key concept:** `git pull --rebase` keeps your branch history linear. Instead of a merge commit every time you pull, your local commits are replayed on top of what came from the remote. This is generally preferred for feature branches.

---

## 2.5 Listing and Cleaning Remote Branches

```bash
git branch -r                        # remote-tracking branches
git ls-remote origin                 # raw ref list from remote (no fetch required)
```

After a remote branch is deleted (by a teammate merging a PR):

```bash
git fetch --prune                    # fetch and delete stale remote-tracking refs
git remote prune origin              # explicit prune without fetching
```

**Try it:**
```bash
git branch -a                        # all branches (local + remote-tracking)
git fetch --prune                    # clean up any stale refs
git branch -a                        # see the difference
```

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Remote-tracking branches | Read-only snapshots of remote state; update on fetch/pull/push |
| `git fetch` | Download remote commits — no local changes |
| `git push -u` | Push a branch and set up tracking in one step |
| `--force-with-lease` | Safer force push — fails if remote has unseen commits |
| `git pull --rebase` | Integrate remote changes without a merge commit |
| `git fetch --prune` | Remove stale remote-tracking refs after branches are deleted |

---

## Further Reading

- [Remote Branches](https://git-scm.com/book/en/v2/Git-Branching-Remote-Branches) — how remote branches work
- [git fetch](https://git-scm.com/docs/git-fetch) — full reference
- [git push](https://git-scm.com/docs/git-push) — full reference including force push safety

---

**Previous:** [2.1 Branch Basics](01-branch-basics.md) | **Next:** [2.3 Tracking Branches and Exercises](03-tracking-branches.md)

# Scenario 05 — Recovering from Disasters

## Situation

Every developer eventually encounters a git "disaster" — an accidental reset, a deleted branch, or a detached HEAD with lost commits. This scenario walks you through the three most common recovery situations.

## Setup

```bash
bash scenarios/05-recovering-from-disasters/setup.sh
cd ~/git-training-sandbox/scenario05
```

The repo has 5 commits on `main` and a branch `experiment/bad-idea` with 2 commits.

---

## Disaster A — Accidental Hard Reset

Simulate the disaster:
```bash
git reset --hard HEAD~3
git log --oneline    # only 2 commits remain! (api, disconnect, db are "gone")
```

Your task: recover the 3 lost commits using `git reflog`.

```bash
git reflog           # find the hash before the reset
git reset --hard <hash>
git log --oneline    # all 5 commits are back
```

---

## Disaster B — Deleted Branch Recovery

After recovering from A, simulate deleting a branch:
```bash
git branch -D experiment/bad-idea    # force delete
git branch                           # branch is gone
```

Your task: recover it using `git reflog`.

```bash
git reflog | grep "experiment"       # find commits that were on the branch
git switch -c experiment/bad-idea <hash>   # recreate the branch
git log --oneline experiment/bad-idea
```

---

## Disaster C — Detached HEAD with Lost Changes

Simulate checking out an old commit directly:
```bash
git switch --detach HEAD~2    # enter detached HEAD state
```

Git warns you that you are in detached HEAD state. Make a commit anyway:
```bash
echo "// experimental" >> src/api.js
git add src/api.js
git commit -m "experiment: detached HEAD commit"
git log --oneline    # commit exists but is not on any branch
```

Now switch away (the commit appears "lost"):
```bash
git switch main      # Git warns: "HEAD detached at..."
git log --oneline    # the detached commit is gone from view
```

Your task: find and save the detached commit:
```bash
git reflog | head -10    # find the detached commit hash
git switch -c rescue/detached-work <hash>
git log --oneline rescue/detached-work
```

---

## Success Criteria

- [ ] Disaster A: All 5 original commits restored to main via reflog
- [ ] Disaster B: `experiment/bad-idea` branch recreated with its 2 commits
- [ ] Disaster C: The detached HEAD commit saved into a new branch `rescue/detached-work`
- [ ] `git reflog` used in each recovery (no re-doing the work manually)

## Key Takeaways

1. **git never deletes committed data immediately** — it stays in the object store
2. **reflog is your first line of defense** — check it before panicking
3. **Commits are only truly gone after `git gc`** removes unreachable objects (default: 30 days)
4. **Always use `--force-with-lease` not `--force`** — prevents overwriting teammates' work

## Solution

See [solution.sh](solution.sh)

# Lesson 5.2: Cherry-Pick Ranges

## Learning Objectives

By the end of this lesson you will be able to:
- Cherry-pick a range of consecutive commits
- Understand the `A..B` vs `A^..B` range notation
- Apply non-consecutive commits individually
- Handle cherry-picking of merge commits

---

## Prerequisites

- **Completed:** Lesson 5.1 — Basic Cherry Pick

---

## 2.1 Range Notation

To cherry-pick a consecutive sequence of commits:

```bash
git cherry-pick A..B        # commits AFTER A through B (A excluded)
git cherry-pick A^..B       # commits FROM A through B (A included)
```

This works the same as `git log` range syntax:
- `A..B` = commits reachable from B but not from A
- `A^..B` = commits reachable from B but not from A's parent (A is included)

**Example:**
```
main: A -- B -- C -- D -- E -- F
```

To apply commits C, D, and E to your release branch:
```bash
git switch release/2.x
git cherry-pick B..E           # picks C, D, E (B is excluded)
# OR
git cherry-pick C^..E          # picks C, D, E (C is included via ^)
```

> **Key concept:** If you forget whether `..` includes or excludes, just use `^..` with the first commit you want — it is always inclusive.

---

## 2.2 Non-Consecutive Commits

For commits that are not consecutive, list them individually:

```bash
git cherry-pick abc1234 ghi9012 mno7890
```

Git applies them in the order listed (left to right).

---

## 2.3 Dry Run

Preview what a range cherry-pick would do without actually applying anything:

```bash
git cherry-pick --no-commit A..B     # stage all changes without committing
git diff --staged                    # review what would be committed
git cherry-pick --abort              # undo the staged changes if you don't want them
```

**Try it:**
```bash
cd ~/git-training-sandbox/ex05

git switch release/1.x
git log --oneline main               # identify a range of commits to inspect

LAST_HASH=$(git log --oneline main | head -1 | awk '{print $1}')
FIRST_HASH=$(git log --oneline main | tail -2 | head -1 | awk '{print $1}')

git cherry-pick --no-commit ${FIRST_HASH}..${LAST_HASH}
git diff --staged                    # what would be applied?
git cherry-pick --abort              # reset without applying
```

---

## 2.4 Cherry-Picking Merge Commits

Cherry-picking a merge commit requires specifying which parent to use:

```bash
git cherry-pick -m 1 <merge-commit-hash>   # use first parent (mainline)
git cherry-pick -m 2 <merge-commit-hash>   # use second parent (feature branch tip)
```

`-m 1` is the most common — it cherry-picks the changes the merge introduced relative to mainline.

> **Key concept:** In most cases, avoid cherry-picking merge commits. Cherry-pick the individual commits that make up the merge instead. Cherry-picking a merge commit only gives you a snapshot of the final state relative to one parent — you may miss important intermediate changes.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| `A..B` | Commits after A through B (A excluded) |
| `A^..B` | Commits from A through B (A included) |
| Non-consecutive | List commits individually in the order you want them applied |
| `--no-commit` | Stage without committing — review before finalizing |
| Merge commits | Use `-m 1` if necessary; prefer cherry-picking individual commits |

---

## Further Reading

- [git cherry-pick](https://git-scm.com/docs/git-cherry-pick) — range syntax and options
- [Revision selection](https://git-scm.com/book/en/v2/Git-Tools-Revision-Selection) — `A..B` and `A^..B` explained

---

**Previous:** [5.1 Basic Cherry Pick](01-basic-cherry-pick.md) | **Next:** [5.3 Cherry-Pick Conflicts](03-cherry-pick-conflicts.md)

# Lesson 5.1: Basic Cherry Pick

## Learning Objectives

By the end of this lesson you will be able to:
- Explain what cherry-pick does and when to use it
- Apply a single commit to a different branch with `git cherry-pick`
- Use the `-x` flag to create an audit trail
- Stage cherry-picked changes without committing using `-n`
- Find the right commit hash to cherry-pick

---

## Prerequisites

- **Completed:** Module 04 — Rebasing
- Sandbox initialized (`bash scripts/init-training.sh`)

---

## 1.1 What Is Cherry Picking?

`git cherry-pick` applies the changes introduced by a specific commit onto your current branch. Think of it as taking the diff from a commit and applying it as a new commit on a different branch.

```
Before:
main:        A -- B -- C(fix) -- D
release/1.x: A -- B

You need C's fix on release/1.x, but not D:

After cherry-pick:
main:        A -- B -- C(fix) -- D
release/1.x: A -- B -- C'(fix)
```

`C'` has the same changes as `C` — same diff — but a new hash (different parent, different timestamp).

> **Key concept:** Cherry-pick copies the *change* from a commit, not the commit itself. The result is a new commit with a new hash on the target branch.

---

## 1.2 Basic Usage

```bash
git switch release/1.x
git cherry-pick abc1234              # apply a single commit
git cherry-pick abc1234 def5678      # apply multiple commits (in order listed)
```

---

## 1.3 Cherry-Pick Options

```bash
git cherry-pick -x abc1234           # append "cherry picked from commit <hash>" to message
git cherry-pick -e abc1234           # open editor to modify the commit message before applying
git cherry-pick -n abc1234           # apply changes but DO NOT commit (stage only)
git cherry-pick --signoff abc1234    # add Signed-off-by trailer
```

### The `-x` Flag — Always Use in Enterprise Settings

The `-x` flag appends a reference to the source commit in the message:

```
fix: handle null token value

(cherry picked from commit abc1234d)
```

This creates an audit trail linking the backport to the original commit. It makes it easy to answer "where did this fix come from?" months later.

> **Key concept:** Always use `-x` when cherry-picking to release or maintenance branches. The audit trail it creates is invaluable for debugging and compliance reviews.

### The `-n` Flag — Stage Without Committing

Useful when cherry-picking multiple commits and combining them into one:

```bash
git cherry-pick -n abc1234
git cherry-pick -n def5678
git cherry-pick -n ghi9012
git commit -m "fix: backport auth fixes to release/1.x"
```

---

## 1.4 Finding the Right Commit Hash

```bash
git log --oneline main                       # list commits on main
git log --oneline main -- src/auth.js        # commits that touched a specific file
git log --grep="fix: null token"             # search by message text
git log --all --oneline | grep "fix:"        # search across all branches
```

**Try it:**
```bash
cd ~/git-training-sandbox/sandbox-workspace
git log --oneline --all                      # find a commit to cherry-pick
git log --oneline main -- src/auth.js        # which commits touched auth?
```

---

## 1.5 Try It: A Basic Cherry Pick

```bash
bash modules/05-cherry-picking/exercises/setup.sh
cd ~/git-training-sandbox/ex05

git log --oneline --all --graph --decorate

HASH=$(git log --oneline main | grep "token validation" | awk '{print $1}')
echo "Hash to cherry-pick: $HASH"

git switch release/1.x
git cherry-pick -x $HASH

git log --oneline                            # see the cherry-picked commit
git show HEAD                                # confirm "(cherry picked from...)" in message
```

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Cherry-pick | Copies the *change* from a commit onto a different branch as a new commit |
| New hash | Cherry-picked commits get new hashes — they are not the same object |
| `-x` flag | Appends the source hash to the commit message — always use in enterprise |
| `-n` flag | Stage without committing — useful to combine multiple picks |

---

## Further Reading

- [git cherry-pick](https://git-scm.com/docs/git-cherry-pick) — full reference
- [Rewriting History](https://git-scm.com/book/en/v2/Git-Tools-Rewriting-History) — cherry-pick in context

---

**Previous:** [Module 04](../04-rebasing/04-rebase-onto.md) | **Next:** [5.2 Cherry-Pick Ranges](02-cherry-pick-range.md)

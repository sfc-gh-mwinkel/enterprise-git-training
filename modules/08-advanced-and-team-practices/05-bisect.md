# Lesson 8.5: Bisect

## Learning Objectives

By the end of this lesson you will be able to:
- Explain how binary search locates a regression in O(log n) steps
- Run a manual bisect session
- Run an automated bisect with a test script
- Write a bisect test script that exits with the correct codes
- Reset after bisect and apply the fix

---

## Prerequisites

- **Completed:** Lesson 8.4 — Git Hooks

---

## 5.1 What Is `git bisect`?

`git bisect` performs a **binary search** through your commit history to identify the exact commit that introduced a bug. Instead of manually checking commits one by one, git bisect halves the search space at each step.

If you have 1,000 commits between "works" and "broken," bisect finds the culprit in about **10 steps** (log₂(1000) ≈ 10).

> **Key concept:** Binary search is exponentially faster than linear search. You mark one commit as "bad" (has the bug) and one as "good" (bug did not exist). Git checks out the midpoint. You test it. Git narrows the range. Repeat ~10 times.

---

## 5.2 Manual Bisect

```bash
git bisect start

git bisect bad                      # current HEAD is broken
git bisect good v1.0.0              # this version was good

# Git checks out the midpoint and tells you N remaining steps.
# Test the checked-out state manually, then:
git bisect good      # if this commit is fine
git bisect bad       # if this commit has the bug

# Repeat until git identifies the culprit:
# "abc1234 is the first bad commit"

git bisect reset     # ALWAYS run this when done — restores your branch
```

---

## 5.3 Automated Bisect

Provide a test script that exits `0` (good/passing) or non-zero (bad/failing):

```bash
git bisect start
git bisect bad HEAD
git bisect good v1.0.0

git bisect run ./test-regression.sh
# OR
git bisect run npm test
# OR
git bisect run node -e "require('./test')"
```

Git runs the script at each midpoint automatically. When done:

```
abc1234 is the first bad commit
commit abc1234
Author: Developer <dev@example.com>
Date:   Tue Mar 12 14:32:10 2024
    feat: add caching layer
```

---

## 5.4 Writing a Bisect Test Script

```bash
cat > test-regression.sh << 'EOF'
#!/bin/sh
# Returns 0 if the feature works, 1 if broken

node -e "
const { sum } = require('./src/calc');
const result = sum([1, 2, 3, 4, 5]);
if (result !== 15) {
  console.error('FAIL: sum returned ' + result + ', expected 15');
  process.exit(1);
}
console.log('PASS');
process.exit(0);
"
EOF
chmod +x test-regression.sh
```

The script must:
- Exit `0` for a good commit
- Exit non-zero (typically `1`) for a bad commit
- Exit `125` to tell bisect to skip this commit (build broken, can't test)

---

## 5.5 Marking Commits to Skip

```bash
git bisect skip                     # skip the current commit
git bisect skip abc1234 def5678     # skip specific commits
```

Use `skip` when a commit cannot be tested (broken build, missing dependency, etc.).

---

## 5.6 After Bisect

```bash
git show <culprit-hash>             # examine the bad commit
git bisect log                      # show the full bisect session history
git bisect reset                    # ALWAYS run — restores HEAD to original branch
```

---

## 5.7 Try It: Find the Bug in the Sandbox

```bash
bash modules/08-advanced-and-team-practices/exercises/setup.sh
cd ~/git-training-sandbox/ex08

# Verify the current state is broken:
node -e "const {sum} = require('./src/calc'); console.log(sum([1,2,3,4,5]));"
# Should be 15 but will be wrong

./test-regression.sh
echo "Exit code: $?"    # non-zero = broken

# Start bisect
git bisect start
git bisect bad HEAD
git bisect good good-start      # the tag marking a known-good commit

# Run automated bisect:
git bisect run ./test-regression.sh

# Inspect the culprit (HEAD points to the bad commit after bisect finishes):
git show HEAD

git bisect reset
```

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Binary search | Finds culprit commit in O(log n) steps |
| `git bisect bad/good` | Mark the broken and known-good states |
| `git bisect run` | Fully automated bisect with a test script |
| Exit codes | `0` = good, non-zero = bad, `125` = skip |
| `git bisect reset` | Always run when done — restores your branch |

---

## Further Reading

- [git bisect](https://git-scm.com/docs/git-bisect) — full reference
- [Debugging with Git](https://git-scm.com/book/en/v2/Git-Tools-Debugging-with-Git) — bisect walkthrough

---

**Previous:** [8.4 Git Hooks](04-git-hooks.md) | **Next:** [8.6 Worktrees and Exercises](06-worktrees.md)

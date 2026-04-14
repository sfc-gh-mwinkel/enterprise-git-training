# Module 08 Exercise — Advanced Practices (Bisect)

## Goal

Use `git bisect` with an automated test script to identify the exact commit that broke the `sum()` function.

## Setup

```bash
bash modules/08-advanced-and-team-practices/exercises/setup.sh
cd ~/git-training-sandbox/ex08
```

After setup:
- There are 8 commits on `main`
- The tag `good-start` marks a known-good commit (sum works correctly)
- Currently, `sum([1,2,3,4,5])` returns the **wrong answer**
- A test script `test-regression.sh` is ready to use

## Tasks

### Task 1 — Verify the Bug

First confirm the current state is broken:
```bash
node -e "const {sum} = require('./src/calc'); console.log(sum([1,2,3,4,5]));"
# Should print 15, but will print something else
```

Run the test script:
```bash
./test-regression.sh       # should exit with non-zero
echo "Exit code: $?"
```

---

### Task 2 — Start Bisect

```bash
git bisect start
git bisect bad HEAD            # current HEAD is broken
git bisect good good-start     # the tag marks a known good state
```

Git will tell you how many commits are in the range and check out the midpoint.

---

### Task 3 — Automated Bisect

Let git run the test script automatically at each midpoint:

```bash
git bisect run ./test-regression.sh
```

Watch the output — git will check out commits, run the test, and narrow down the range. It will end with:

```
<hash> is the first bad commit
```

---

### Task 4 — Inspect the Culprit

Look at the commit git identified:
```bash
git show <culprit-hash>
git show <culprit-hash> --stat
```

What change introduced the bug?

---

### Task 5 — End Bisect

Always reset after bisect:
```bash
git bisect reset
git log --oneline   # back to HEAD
```

---

### Task 6 — Fix the Bug

Now that you know which commit broke `sum()`, fix it:

```bash
# The bug is: sum initializes total to 1 instead of 0
# Edit src/calc.js to change: let total = 1  →  let total = 0
git add src/calc.js
git commit -m "fix: correct sum initialization (was 1, should be 0)"
./test-regression.sh   # should now exit 0
```

---

### Bonus Task — Stash Practice

While fixing the bug, also try this stash workflow:
```bash
# Start editing src/calc.js for the fix
echo "// WIP" >> src/calc.js

# An urgent question comes in: quickly stash and check another file
git stash push -m "WIP: fixing sum initialization"
git log --oneline -3    # inspect without your WIP in the way

# Resume
git stash pop
# Continue and commit
```

---

## Success Criteria

- [ ] `git bisect run` identifies the exact commit with the bug
- [ ] You can explain what line in that commit caused the regression
- [ ] `./test-regression.sh` exits 0 after your fix
- [ ] `git bisect reset` was run before the fix

## Solution

See [solution.sh](solution.sh)

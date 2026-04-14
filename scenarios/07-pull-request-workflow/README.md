# Scenario 07 — Pull Request Workflow

**Modules exercised:** 02, 03, 04, 07

---

## Situation

Your team uses a PR-based workflow. You have been assigned to add `validateOrder()` to the orders module. The process:

1. Open a feature branch and push it
2. A teammate reviews your diff and requests changes
3. You address the feedback and push updates
4. The reviewer approves — you merge to main and clean up

This scenario simulates the full cycle with **two separate clones** standing in for two developers.

---

## Setup

```bash
bash scenarios/07-pull-request-workflow/setup.sh
cd ~/git-training-sandbox/scenario07
```

After setup:
- `scenario07-origin.git` — bare shared remote
- `scenario07/` — your (Author) working clone
- `scenario07-reviewer/` — your teammate's clone

---

## Tasks

### Task 1 — Open a Feature Branch

In `scenario07/` (your clone):

```bash
git switch -c feature/validate-order
```

Add `validateOrder()` to `src/orders.js`:
```js
function validateOrder(order) {
  if (!order.item) throw new Error('item is required');
  if (order.qty <= 0) throw new Error('qty must be positive');
  return true;
}
module.exports = { createOrder, cancelOrder, validateOrder };
```

Commit and push:
```bash
git add src/orders.js
git commit -m "feat: add validateOrder function"
git push -u origin feature/validate-order
```

---

### Task 2 — Reviewer Inspects the Branch

Switch to the reviewer's clone:

```bash
cd ~/git-training-sandbox/scenario07-reviewer
git fetch origin
git switch -t origin/feature/validate-order
```

Review the diff:
```bash
git diff origin/main...HEAD          # changes introduced by the feature branch
git log --oneline origin/main..HEAD  # commits not yet on main
```

The reviewer notices `validateOrder` doesn't check stock availability. Feedback:
> "Should call `checkStock()` to verify sufficient inventory before accepting the order."

---

### Task 3 — Address the Feedback

Back in `scenario07/` (author's clone):

```bash
cd ~/git-training-sandbox/scenario07
git pull origin feature/validate-order
```

Update `src/orders.js` to import and use `checkStock`:
```js
const { checkStock } = require('./inventory');

function validateOrder(order) {
  if (!order.item) throw new Error('item is required');
  if (order.qty <= 0) throw new Error('qty must be positive');
  if (checkStock(order.item) < order.qty) throw new Error('insufficient stock');
  return true;
}
```

```bash
git add src/orders.js
git commit -m "fix: address review feedback — add stock check to validateOrder"
git push origin feature/validate-order
```

---

### Task 4 — Reviewer Re-Checks and Approves

In the reviewer's clone, pull the update and re-examine:

```bash
cd ~/git-training-sandbox/scenario07-reviewer
git pull origin feature/validate-order
git log --oneline origin/main..HEAD   # should show 2 commits now
git diff origin/main...HEAD           # final diff
```

Looks good — approved.

---

### Task 5 — Merge to Main

Back in the author's clone, merge with `--no-ff` to preserve the PR boundary:

```bash
cd ~/git-training-sandbox/scenario07
git switch main
git merge --no-ff feature/validate-order -m "feat: merge validate-order feature (#1)"
git push origin main
```

Clean up the branch:
```bash
git branch -d feature/validate-order
git push origin --delete feature/validate-order
```

Verify the merge commit exists:
```bash
git log --oneline --graph --decorate -6
```

---

### Task 6 — Understand the Key Commands

| What you need | Command |
|---|---|
| See what changed on a branch vs main | `git diff main...feature/my-branch` |
| See only the commits unique to the branch | `git log --oneline main..feature/my-branch` |
| Fetch and inspect without checking out | `git fetch && git log origin/feature/my-branch` |
| Merge preserving the PR boundary | `git merge --no-ff` |
| Delete remote branch after merge | `git push origin --delete feature/my-branch` |

> **Note:** `main..branch` (two dots) = commits reachable from branch but not main.
> `main...branch` (three dots) = symmetric diff — used with `git diff` to show
> only what the branch actually changed relative to the merge base.

---

## Success Criteria

- [ ] `feature/validate-order` has 2 commits before the merge (original + feedback fix)
- [ ] `git log --oneline --graph` on `main` shows a merge commit (`Merge branch...`)
- [ ] `feature/validate-order` is deleted locally and remotely after the merge
- [ ] `validateOrder({item:'widget', qty:999})` throws "insufficient stock"
- [ ] `validateOrder({item:'widget', qty:5})` returns `true`

## Solution

See [solution.sh](solution.sh)

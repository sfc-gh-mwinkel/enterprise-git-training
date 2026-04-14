# Lesson 3.4: Merge Strategies and Module Exercises

## Learning Objectives

By the end of this lesson you will be able to:
- Choose between `--no-ff`, `--squash`, and `--ff-only` based on team strategy
- Understand the history each merge strategy produces
- Compare outputs of different strategies on the same branch
- Complete the Module 03 hands-on exercises

---

## Prerequisites

- **Completed:** Lessons 3.1–3.3

---

## 4.1 The Four Merge Flags

### Default — Fast-Forward When Possible

```bash
git merge feature/login
```

- Fast-forwards if the target branch has not diverged
- Creates a three-way merge commit if both branches diverged
- Most permissive — git chooses the approach
- Produces inconsistent history (sometimes linear, sometimes not)

---

### `--no-ff` — Always Create a Merge Commit

```bash
git merge --no-ff feature/login -m "feat: merge login feature"
```

- Always creates a merge commit, even if fast-forward was possible
- Preserves the branch topology in history
- Makes it easy to see what commits belonged to a feature
- Standard in **GitFlow** and most enterprise workflows

Pros: visible feature grouping, easy to revert an entire feature  
Cons: noisier graph; many merge commits on a busy codebase

---

### `--squash` — Collapse to One Commit

```bash
git merge --squash feature/login
git commit -m "feat: add login (squashed)"
```

- Collapses all commits from the feature branch into one staged set of changes
- Does NOT create a merge commit — you create a regular commit
- The source branch is NOT marked as merged (`git branch --merged` won't include it)
- Standard in **GitHub Flow** and **Trunk-Based Development** (via PR squash)

```bash
git branch -D feature/login          # must force-delete after squash merge
```

> **Key concept:** After a `--squash` merge, git does not know the branch was merged. You must delete the branch with `-D` (force delete) instead of `-d`.

Pros: cleanest linear history; each feature is one commit — easy to revert  
Cons: loses individual commit granularity; branch relationship invisible in history

---

### `--ff-only` — Fail if Not Fast-Forward

```bash
git merge --ff-only feature/login
```

- Succeeds only if fast-forward is possible
- Fails with `fatal: Not possible to fast-forward, aborting.` if branches diverged
- Used by teams that require developers to rebase before merging
- Ensures a perfectly linear main branch

---

## 4.2 Choosing a Strategy

| Team Model | Recommended Strategy |
|---|---|
| GitFlow (scheduled releases) | `--no-ff` |
| GitHub Flow (PR + squash) | `--squash` |
| Trunk-Based Development | `--squash` or `--ff-only` after rebase |
| Personal cleanup before merge | rebase first, then `--ff-only` |

### Decision Tree

```
Want to preserve individual commits AND branch topology?
├── YES → --no-ff
└── NO
    ├── Want one clean commit per feature? → --squash
    └── Want linear commits intact? → rebase first, then --ff-only
```

---

## 4.3 Comparing Strategy Outputs

Given this branch:
```
main:    A -- B
feature: A -- B -- C (fix typo) -- D (fix again) -- E (real work)
```

After merging feature into main:

**`--no-ff`:**
```
main: A -- B -- C -- D -- E -- M (merge commit)
```

**`--squash` + commit:**
```
main: A -- B -- S (single commit: changes from C+D+E)
```

**Rebase + `--ff-only`:**
```
main: A -- B -- C' -- D' -- E' (commits replayed, new hashes)
```

None is objectively superior — they reflect team values around history legibility.

---

## 4.4 Module 03 Exercises

### Setup

```bash
bash modules/03-merging/exercises/setup.sh
cd ~/git-training-sandbox/ex03
```

After setup, your history looks like this:
```
* (HEAD -> main) feat: add validation placeholder on main
* feat: add truncate utility with type check
| * (feature/validation) feat: add validation module
|/
* feat: add capitalize utility
* chore: initial project
```

Both `main` and `feature/validation` have modified `src/validation.js` differently.

---

### Task 1 — Inspect Before Merging

```bash
git log --oneline --graph --all --decorate
git diff main..feature/validation
git diff main...feature/validation       # changes on feature since it branched
```

---

### Task 2 — Attempt the Merge (Produce a Conflict)

```bash
git switch main
git merge feature/validation
# CONFLICT (content): Merge conflict in src/validation.js
git status
cat src/validation.js                    # read the conflict markers
```

---

### Task 3 — Resolve the Conflict

Edit `src/validation.js` to combine both versions — keep the regex `isEmail` from main AND add the `isRequired` function from the feature branch:

```javascript
function isEmail(value) {
  return typeof value === 'string' && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);
}

function isRequired(value) {
  return value !== null && value !== undefined && value !== '';
}

module.exports = { isEmail, isRequired };
```

```bash
git add src/validation.js
git commit                               # accept the default merge message
git log --oneline --graph --all --decorate
```

---

### Task 4 — Compare `--squash` vs `--no-ff`

Reset to before the merge:
```bash
git reset --hard HEAD~1
git log --oneline --graph --all --decorate
```

**Try `--squash`:**
```bash
git switch -c experiment/squash-test main
git merge --squash feature/validation
git status                               # all changes staged, no commit yet
git commit -m "feat: merge validation module (squashed)"
git log --oneline --graph --all --decorate
```

**Try `--no-ff`:**
```bash
git switch -c experiment/no-ff-test main
git merge --no-ff feature/validation
# Resolve conflict again, then:
git add src/validation.js
git commit -m "feat: merge validation module (no-ff)"
git log --oneline --graph --all --decorate
```

Compare the graphs:
- `--squash` branch: linear, no branch structure visible
- `--no-ff` branch: explicit merge commit showing the branch was merged

---

### Success Criteria

- [ ] You manually resolved the merge conflict
- [ ] `git log --oneline --graph` shows a merge commit with two parents
- [ ] You can articulate the difference between `--squash` and `--no-ff` outputs

### Solution

See [`exercises/solution.sh`](exercises/solution.sh) for the scripted equivalent.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| `--no-ff` | Always creates a merge commit; preserves branch topology |
| `--squash` | Collapses all branch commits to one staged change |
| `--ff-only` | Fails if branches have diverged; enforces linear history |
| Strategy choice | Follows from your team's branching model (GitFlow → `--no-ff`; GitHub Flow → `--squash`) |

---

## Further Reading

- [git merge strategies](https://git-scm.com/docs/git-merge#_merge_strategies) — full strategy reference
- [A successful git branching model](https://nvie.com/posts/a-successful-git-branching-model/) — Vincent Driessen's GitFlow (uses `--no-ff`)
- [GitHub Flow](https://docs.github.com/en/get-started/using-github/github-flow) — squash merge approach

---

**Previous:** [3.3 Merge Conflicts](03-merge-conflicts.md) | **Next:** [Module 04 — Rebasing](../04-rebasing/01-basic-rebase.md)

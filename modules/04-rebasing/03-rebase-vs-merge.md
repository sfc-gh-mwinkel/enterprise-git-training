# Lesson 4.3: Rebase vs Merge

## Learning Objectives

By the end of this lesson you will be able to:
- Articulate the core difference between merge and rebase history
- Apply the Golden Rule of rebasing
- Choose between merge and rebase based on context
- Describe the hybrid workflow (rebase to clean up, merge to integrate)

---

## Prerequisites

- **Completed:** Lessons 4.1–4.2

---

## 3.1 The Core Difference

| | Merge | Rebase |
|---|---|---|
| History model | Preserves exact history including branch topology | Rewrites history to appear linear |
| Commit hashes | Unchanged | New hashes for replayed commits |
| Merge commit | Creates one (for non-FF merges) | Never creates one |
| Conflict resolution | Once, at the merge point | Once per commit being replayed |
| Safety on shared branches | Always safe | **Never safe** on shared branches |

---

## 3.2 The Golden Rule of Rebasing

**Never rebase commits that exist on a public or shared branch.**

Here is why: If Alice rebases `feature/auth` after Bob has already cloned or pulled it:
- Alice force-pushes: `feature/auth` has new commit hashes
- Bob's local branch still has the old hashes
- Their histories have diverged — git treats them as unrelated
- The result is a confusing mess that is painful to reconcile

The **safe zone** for rebasing:
- Local-only commits that have never been pushed
- Your own personal feature branch that only you are working on (force push after rebase)

> **Key concept:** The Golden Rule — never rebase shared history — is the most important rule in git. Violating it forces your teammates to do painful recovery work. When in doubt, merge.

---

## 3.3 When to Use Merge

Use merge when:
- Integrating a completed feature into `main` or `develop`
- Merging a release or hotfix branch
- The branch is shared with teammates
- You want a visible record of when and how branches were combined
- Producing a `git log` that accurately reflects parallel development

```bash
git merge --no-ff feature/auth -m "feat: merge auth feature"
```

---

## 3.4 When to Use Rebase

Use rebase when:
- Updating your feature branch with changes from main (staying current)
- Cleaning up WIP commits before opening a PR
- You want a linear, bisectable history
- The branch is local-only or you are the sole contributor

```bash
git fetch origin
git rebase origin/main       # bring feature branch up to date, no merge commit
```

---

## 3.5 Visual Comparison

### 3 features merged with `--no-ff`:
```
*   Merge feature/payments
|\
| * feat: add payment processing
| * feat: add payment model
|/
*   Merge feature/auth
|\
| * feat: add auth tests
| * feat: add auth module
|/
* chore: initial scaffold
```

### 3 features squash-merged (or rebased + FF):
```
* feat: add payment processing
* feat: add auth module
* feat: add Router class
* chore: initial scaffold
```

Neither is objectively better. Non-linear history shows the story of how the product was built. Linear history is easier to bisect and browse.

---

## 3.6 The Hybrid Workflow

Many teams combine both:

1. Developer **rebases** feature branch on latest `main` (staying current, linear history)
2. Developer uses **interactive rebase** to squash WIP commits
3. PR reviewer **merges** with `--no-ff` or squash merge

This gives:
- Clean `main` history (no WIP noise)
- Each feature visible as a logical unit
- The feature branch history preserved before deletion if granularity is needed later

```bash
# Developer workflow:
git fetch origin
git rebase origin/main           # step 1: stay current
git rebase -i origin/main        # step 2: squash WIP commits
git push --force-with-lease      # push cleaned branch

# Reviewer/CI merges:
git merge --no-ff feature/auth
```

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| The Golden Rule | Never rebase commits on shared branches |
| Merge = record | History shows exactly what happened, including parallel work |
| Rebase = rewrite | History is linearized — no merge commits |
| Hybrid workflow | Rebase to clean up locally; merge to integrate into shared branches |

---

## Further Reading

- [Rebasing vs Merging](https://git-scm.com/book/en/v2/Git-Branching-Rebasing#_rebase_vs_merge) — the trade-offs explained
- [The Case for Pull Rebase](https://git-scm.com/docs/git-config#Documentation/git-config.txt-pullrebase) — `pull.rebase` configuration

---

**Previous:** [4.2 Interactive Rebase](02-interactive-rebase.md) | **Next:** [4.4 Rebase --onto and Exercises](04-rebase-onto.md)

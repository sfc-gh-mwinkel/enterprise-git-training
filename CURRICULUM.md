# Curriculum Map

Complete learning objectives, module durations, and prerequisite chains for the Enterprise Git Training course.

---

## Learning Objectives

By the end of this curriculum, a learner will be able to:

1. Manage commits, staging, and history with confidence
2. Create and maintain local and remote branches
3. Execute all major merge strategies and resolve conflicts
4. Rebase (basic and interactive) to produce clean, reviewable history
5. Cherry-pick commits to backport fixes across release lines
6. Safely revert, reset, and recover from destructive operations using reflog
7. Design and operate GitFlow, Trunk-Based Development, and GitHub Flow branching models
8. Apply advanced tooling: stash, worktrees, bisect, hooks, submodules, annotated tags
9. Lead or participate in enterprise code review and release management processes

---

## Module Overview

### Module 01 — Foundations
**Estimated time:** 1-2 hours
**Prerequisites:** Git installed, terminal familiarity

| Lesson | File |
|--------|------|
| Repository Setup | `01-repo-setup.md` |
| Staging and Committing | `02-staging-and-committing.md` |
| Viewing History | `03-viewing-history.md` |
| Config and Aliases | `04-config-and-aliases.md` |

**Exercise tasks:** Initialize a repo, build structured commit history, read it back with log flags, search history with `git log -S` pickaxe and `--grep`.

---

### Module 02 — Branching
**Estimated time:** 1 hour
**Prerequisites:** Module 01

| Lesson | File |
|--------|------|
| Branch Basics | `01-branch-basics.md` |
| Remote Branches | `02-remote-branches.md` |
| Tracking Branches | `03-tracking-branches.md` |

**Exercise:** Create a feature branch, push to remote, confirm tracking, delete after merge.

---

### Module 03 — Merging
**Estimated time:** 1.5-2 hours
**Prerequisites:** Module 02

| Lesson | File |
|--------|------|
| Fast-Forward Merge | `01-fast-forward-merge.md` |
| Three-Way Merge | `02-three-way-merge.md` |
| Merge Conflicts | `03-merge-conflicts.md` |
| Merge Strategies | `04-merge-strategies.md` |

**Exercise:** Produce and resolve a merge conflict; compare `--squash` vs `--no-ff` output.

---

### Module 04 — Rebasing
**Estimated time:** 2-3 hours
**Prerequisites:** Module 03

| Lesson | File |
|--------|------|
| Basic Rebase | `01-basic-rebase.md` |
| Interactive Rebase | `02-interactive-rebase.md` |
| Rebase vs Merge | `03-rebase-vs-merge.md` |
| Rebase --onto | `04-rebase-onto.md` |

**Exercise tasks:** Clean up 6 noisy WIP commits into 2 logical commits using interactive rebase. Safe-push a rebased branch using `--force-with-lease`.

---

### Module 05 — Cherry Picking
**Estimated time:** 1 hour
**Prerequisites:** Module 04

| Lesson | File |
|--------|------|
| Basic Cherry Pick | `01-basic-cherry-pick.md` |
| Cherry Pick Ranges | `02-cherry-pick-range.md` |
| Cherry Pick Conflicts | `03-cherry-pick-conflicts.md` |
| When to Cherry Pick | `04-when-to-cherry-pick.md` |

**Exercise:** Backport a bugfix from `main` to a `release/1.x` branch.

---

### Module 06 — Reverting and Recovery
**Estimated time:** 1.5-2 hours
**Prerequisites:** Module 05

| Lesson | File |
|--------|------|
| git revert | `01-git-revert.md` |
| git reset | `02-git-reset.md` |
| git restore | `03-git-restore.md` |
| Reflog Recovery | `04-reflog-recovery.md` |

**Exercise tasks:** Recover commits "lost" to an accidental `reset --hard` using reflog. Remove untracked build artifacts with `git clean -nfd` / `-fd`.

---

### Module 07 — Enterprise Branch Strategies
**Estimated time:** 2-3 hours
**Prerequisites:** Module 06

| Lesson | File |
|--------|------|
| GitFlow | `01-gitflow.md` |
| Trunk-Based Development | `02-trunk-based-development.md` |
| GitHub Flow | `03-github-flow.md` |
| Strategy Comparison | `04-strategy-comparison.md` |
| Release Management | `05-release-management.md` |
| Hotfix Workflow | `06-hotfix-workflow.md` |

**Exercise:** Simulate a complete GitFlow release + hotfix cycle.

---

### Module 08 — Advanced and Team Practices
**Estimated time:** 2-3 hours
**Prerequisites:** Module 07

| Lesson | File |
|--------|------|
| Stash | `01-stash.md` |
| Tags and Releases | `02-tags-and-releases.md` |
| Submodules | `03-submodules.md` |
| Git Hooks | `04-git-hooks.md` |
| Bisect | `05-bisect.md` |
| Worktrees | `06-worktrees.md` |

**Exercise:** Use `git bisect` with an automated test to identify a regression commit.

---

## Real-World Scenarios

These capstone exercises combine skills from multiple modules. Complete them after finishing Module 08.

| Scenario | Modules Exercised |
|----------|-------------------|
| [01 — Hotfix in Production](scenarios/01-hotfix-in-production/) | 02, 03, 05, 07 |
| [02 — Release Branch Management](scenarios/02-release-branch-management/) | 03, 04, 07 |
| [03 — Untangling Messy History](scenarios/03-untangling-messy-history/) | 04 |
| [04 — Backport Cherry Pick](scenarios/04-backport-cherry-pick/) | 05 |
| [05 — Recovering from Disasters](scenarios/05-recovering-from-disasters/) | 06 |
| [06 — Stash: Interrupted Workflow](scenarios/06-stash-interrupted-workflow/) | 01, 02, 08 |
| [07 — Pull Request Workflow](scenarios/07-pull-request-workflow/) | 02, 03, 04, 07 |

---

## Quick Reference

| I want to... | Start at |
|---|---|
| Learn git from scratch | Module 01 |
| Get better at merge conflicts | Module 03 |
| Clean up my commit history | Module 04 |
| Backport a fix to an old release | Module 05 |
| Undo something I shouldn't have done | Module 06 |
| Choose a branching model for my team | Module 07 |
| Find which commit broke a test | Module 08 (bisect) |
| Save WIP and context-switch | Scenario 06 (stash) |
| Practice a full PR review cycle | Scenario 07 |
| Find when a bug was introduced | Module 01 (`git log -S`) |

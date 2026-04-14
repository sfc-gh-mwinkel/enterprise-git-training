# Enterprise Git Training

A comprehensive, hands-on git training curriculum for professional developers and teams. This course takes you from git fundamentals through advanced enterprise workflows, with each module building directly on the previous one.

---

## Prerequisites

- Git installed (`git --version` should return 2.30+)
- A terminal (bash or zsh)
- Basic comfort with the command line

---

## How to Use This Repository

### First-Time Setup

Run the initialization script to create a sandbox practice repository on your machine:

```bash
bash scripts/init-training.sh
```

This creates `~/git-training-sandbox/` with:
- A bare "remote" (`sandbox-origin.git`) simulating a shared team server
- A working clone (`sandbox-workspace/`) with a sample project and pre-populated commit history

### Completing a Module

1. Read the lesson files in the module directory (numbered for order)
2. When ready for the exercise, run the exercise setup script:
   ```bash
   bash modules/<module>/exercises/setup.sh
   ```
3. Follow `modules/<module>/exercises/README.md` for exercise instructions
4. Check your work against `modules/<module>/exercises/solution.sh`

### Resetting an Exercise

If you want to start an exercise fresh:

```bash
bash scripts/reset-module.sh <module-number>
# Example:
bash scripts/reset-module.sh 04
```

---

## Curriculum

| Module | Topic | Key Skills |
|--------|-------|------------|
| [01](modules/01-foundations/) | Foundations | init, commit, log, diff, config, `log -S` |
| [02](modules/02-branching/) | Branching | branch, switch, push, fetch, tracking |
| [03](modules/03-merging/) | Merging | merge, conflict resolution, merge strategies |
| [04](modules/04-rebasing/) | Rebasing | rebase, interactive rebase, `--force-with-lease` |
| [05](modules/05-cherry-picking/) | Cherry Picking | cherry-pick, backporting, conflict resolution |
| [06](modules/06-reverting-and-recovery/) | Reverting & Recovery | revert, reset, restore, reflog, `git clean` |
| [07](modules/07-enterprise-branch-strategies/) | Enterprise Strategies | GitFlow, Trunk-Based Dev, GitHub Flow |
| [08](modules/08-advanced-and-team-practices/) | Advanced Practices | stash, bisect, hooks, submodules, worktrees |

After completing all modules, work through the [scenarios/](scenarios/) directory for end-to-end real-world simulations.

### Scenarios

| Scenario | Focus |
|----------|-------|
| [01 — Hotfix in Production](scenarios/01-hotfix-in-production/) | Emergency fix on a tagged release |
| [02 — Release Branch Management](scenarios/02-release-branch-management/) | GitFlow release + hotfix cycle |
| [03 — Untangling Messy History](scenarios/03-untangling-messy-history/) | Interactive rebase cleanup |
| [04 — Backport Cherry Pick](scenarios/04-backport-cherry-pick/) | Backport a fix to an older release |
| [05 — Recovering from Disasters](scenarios/05-recovering-from-disasters/) | reflog recovery after destructive resets |
| [06 — Stash: Interrupted Workflow](scenarios/06-stash-interrupted-workflow/) | Save WIP, fix a bug, restore and continue |
| [07 — Pull Request Workflow](scenarios/07-pull-request-workflow/) | Full PR cycle with two clones and code review |

---

## Cheatsheets

- [Command Reference](cheatsheets/commands-reference.md)
- [Branching Strategies](cheatsheets/branching-strategies.md)
- [Conflict Resolution](cheatsheets/conflict-resolution.md)

---

## Course Flow

```
Foundations → Branching → Merging → Rebasing
    → Cherry Picking → Reverting/Recovery
        → Enterprise Strategies → Advanced Practices
            → Real-World Scenarios
```

Each module has an estimated completion time listed in its `README.md`. A motivated learner can complete the full curriculum in 2-3 days; a team working at a comfortable pace should plan for 1-2 weeks.

---

## Fiscal / Version Notes

This curriculum covers git 2.30+ command syntax. Some commands (notably `git switch` and `git restore`) were introduced in git 2.23 and are preferred over the older `git checkout` equivalents throughout this course.

# Scenario 03 — Untangling Messy History

## Situation

A developer built a search feature with poor commit discipline — 5 WIP commits for what should be 1, plus an index builder commit and a test commit. The branch is not yet merged. You need to clean up the history before merging.

## Setup

```bash
bash scenarios/03-untangling-messy-history/setup.sh
cd ~/git-training-sandbox/scenario03
```

Current `feature/search` history (7 commits on top of main):
```
tests
feat: add index builder
done almost
wip highlight
wip: filter works
wip
chore: initial   (shared base)
```

## Your Tasks

Use `git rebase -i` to transform this into exactly **3 clean commits**:

1. `feat: add search module with filter and highlight`
2. `feat: add index builder`
3. `test: add search module tests`

The final file content must remain identical — only the commit structure changes.

## Strategy

1. `git switch feature/search`
2. `git rebase -i main` (or `git rebase -i HEAD~7`)
3. In the todo file:
   - `pick` the first WIP commit (will be reworded)
   - `fixup` the next 4 WIP commits (they all belong to the search module)
   - `pick` the index builder commit (reword)
   - `pick` the tests commit (reword)
4. Use `reword` for the first `pick` and the index builder to fix commit messages

## Success Criteria

- [ ] `git log --oneline main..feature/search` shows exactly 3 commits
- [ ] None of the 3 commit messages contain "wip", "done almost", or "tests" (raw)
- [ ] `cat src/search.js` shows the complete search + highlight implementation
- [ ] `node tests/search.test.js` runs and passes

## Solution

See [solution.sh](solution.sh)

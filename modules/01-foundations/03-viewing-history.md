# Lesson 1.3: Viewing History

## Learning Objectives

By the end of this lesson you will be able to:
- Read and filter git log output in multiple formats
- Inspect individual commits with `git show`
- Compare changes between commits and branches with `git diff`
- Identify who changed a specific line with `git blame`
- Navigate history using relative refs (`HEAD~3`, `HEAD^`)

---

## Prerequisites

- **Completed:** Lessons 1.1–1.2
- A repo with commit history (run `bash scripts/init-training.sh` to create one)

---

## 3.1 Reading History with `git log`

`git log` is your window into the full commit history of a repository.

```bash
git log                                        # full log, most recent first
git log --oneline                              # one line per commit: hash + subject
git log --oneline --graph                      # ASCII branch/merge graph
git log --oneline --graph --all                # include all branches
git log --oneline --graph --all --decorate     # show branch/tag labels
git log -n 5                                   # last 5 commits only
git log --since="2 weeks ago"                  # commits within a time range
git log --author="Alice"                       # filter by author
git log -- src/auth.js                         # commits that touched a specific file
git log main..feature/auth                     # commits on feature/auth not in main
git log --follow src/utils.js                  # follow file across renames
```

> **Key concept:** `git log --oneline --graph --all --decorate` is the most useful single git command for understanding the state of a repo. You'll use it constantly. Add it as an alias (covered in Lesson 1.4).

**Try it:**
```bash
cd ~/git-training-sandbox/sandbox-workspace
git log --oneline --graph --all --decorate
git log --oneline -- src/auth.js               # which commits touched auth.js?
git log --oneline main..feature/auth           # what's on the feature branch but not main?
```

### Custom Log Format

```bash
git log --pretty=format:"%h %ad %an | %s" --date=short
```

| Format | Meaning |
|--------|---------|
| `%h` | Abbreviated commit hash |
| `%H` | Full commit hash |
| `%s` | Subject (first line of message) |
| `%an` | Author name |
| `%ae` | Author email |
| `%ad` | Author date |
| `%d` | Ref names (branches, tags) |

---

## 3.2 Inspecting a Commit with `git show`

```bash
git show                          # show the latest commit + its full diff
git show abc1234                  # show a specific commit by hash
git show HEAD~3                   # show the commit 3 steps before HEAD
git show HEAD:src/utils.js        # show a file's contents at HEAD
git show abc1234:src/utils.js     # show a file's contents at a specific commit
git show --stat abc1234           # show summary of changed files only (no diff)
```

**Try it:**
```bash
git show HEAD                     # what did the last commit change?
git show HEAD --stat              # just the file names and counts
git show HEAD:src/app.js          # what does app.js look like at HEAD?
```

---

## 3.3 Comparing Changes with `git diff`

```bash
git diff                          # working tree vs staging area (unstaged changes)
git diff --staged                 # staging area vs last commit
git diff HEAD                     # working tree + staging vs last commit
git diff abc1234 def5678          # between two specific commits
git diff main..feature/auth       # between two branches
git diff main...feature/auth      # changes on feature/auth since it branched off main
git diff HEAD~1 HEAD -- src/app.js  # a specific file between two commits
```

### Reading Diff Output

```
diff --git a/src/utils.js b/src/utils.js
index 3a5c9e2..7b1d4f8 100644
--- a/src/utils.js
+++ b/src/utils.js
@@ -10,6 +10,12 @@ function formatDate(date) {
   return date.toISOString().split('T')[0];
 }
 
+function slugify(str) {
+  return str.toLowerCase().replace(/\s+/g, '-').replace(/[^\w-]/g, '');
+}
```

- Lines starting with `+` were added
- Lines starting with `-` were removed
- Context lines (no prefix) are shown for reference

> **Key concept:** Use `git diff main...feature/auth` (three dots) to see only the changes that the feature branch introduced — not changes that happened on main while you were working. Three dots finds the merge base and diffs from there.

**Try it:**
```bash
git diff main..feature/auth       # all diffs between the tips of both branches
git diff main...feature/auth      # only what feature/auth added since branching
```

---

## 3.4 Auditing Lines with `git blame`

Find out who last changed each line of a file — and when:

```bash
git blame src/utils.js
git blame -L 10,20 src/utils.js     # lines 10-20 only
git blame -w src/utils.js           # ignore whitespace changes
git blame --follow src/utils.js     # follow the file across renames
```

Sample output:
```
abc1234 (Alice Smith 2024-01-15 14:32:10 +0000  1) const logger = {
def5678 (Bob Jones  2024-01-16 09:10:00 +0000  2)   info(msg) {
```

> **Key concept:** `git blame` shows the last commit to touch each line. It is not an accusation tool — it is a navigation tool for understanding context. Once you find the commit hash, use `git show <hash>` to understand the full change.

---

## 3.5 Navigating with Relative Refs

Instead of copy-pasting hashes, navigate history with relative notation:

| Ref | Meaning |
|-----|---------|
| `HEAD` | Current commit |
| `HEAD~1` or `HEAD~` | One commit before HEAD |
| `HEAD~3` | Three commits before HEAD |
| `HEAD^` | First parent of HEAD (same as `HEAD~1` for normal commits) |
| `HEAD^2` | Second parent of HEAD (only on merge commits — the merged branch tip) |
| `abc1234` | A specific commit by hash (can use first 7+ chars) |
| `main@{yesterday}` | Where main was yesterday |

**Try it:**
```bash
git show HEAD~1                   # what was the commit before the latest?
git show HEAD~3                   # three commits ago
git diff HEAD~2 HEAD              # what changed in the last two commits?
git log HEAD~5..HEAD --oneline    # last 5 commits
```

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| `git log --oneline --graph --all` | Your go-to command for understanding repo state |
| `git show <commit>` | Inspect any commit's changes in detail |
| `git diff` vs `git diff --staged` | Unstaged changes vs what will be committed |
| `git diff main...feature` | Three-dot diff: only what the feature branch added |
| `git blame` | Find who last changed each line — navigate to that commit with `git show` |
| Relative refs | `HEAD~3`, `HEAD^` navigate history without copy-pasting hashes |

---

## Further Reading

- [Viewing the Commit History](https://git-scm.com/book/en/v2/Git-Basics-Viewing-the-Commit-History) — full `git log` reference
- [git diff](https://git-scm.com/docs/git-diff) — complete diff documentation
- [git blame](https://git-scm.com/docs/git-blame) — line-level history

---

**Previous:** [1.2 Staging and Committing](02-staging-and-committing.md) | **Next:** [1.4 Config, Aliases, and Exercises](04-config-and-aliases.md)

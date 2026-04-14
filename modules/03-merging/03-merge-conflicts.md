# Lesson 3.3: Merge Conflicts

## Learning Objectives

By the end of this lesson you will be able to:
- Identify why and when a merge conflict occurs
- Read conflict markers and understand each section
- Resolve conflicts manually and with a merge tool
- Handle special conflict types (deleted files, rename conflicts)
- Apply best practices to prevent conflicts proactively

---

## Prerequisites

- **Completed:** Lessons 3.1–3.2

---

## 3.1 When Do Conflicts Occur?

A conflict occurs when both branches modify the **same lines** of the same file in **different ways**. Git cannot automatically decide which version is correct.

Conflicts can also occur when:
- One branch deletes a file that the other branch modifies
- Both branches add a new file at the same path with different content
- A file is renamed on one branch and modified on the other

> **Key concept:** A conflict is not an error — it is a question. Git is saying: "Both branches changed this, and I don't know which you want." Your job is to answer that question.

---

## 3.2 Anatomy of Conflict Markers

When git detects a conflict, it writes markers into the file:

```
<<<<<<< HEAD
function validateToken(token) {
  return token && token.length > 8;
}
=======
function validateToken(token) {
  if (!token || typeof token !== 'string') return false;
  return token.startsWith('Bearer ') && token.length > 10;
}
>>>>>>> feature/auth
```

| Section | Meaning |
|---------|---------|
| `<<<<<<< HEAD` to `=======` | Your current branch's version |
| `=======` to `>>>>>>> feature/auth` | The incoming branch's version |

You must **manually edit** the file to the desired final result and remove **all** conflict markers before staging.

---

## 3.3 Step-by-Step Conflict Resolution

```bash
# 1. A merge conflict occurs
git merge feature/auth
# CONFLICT (content): Merge conflict in src/auth.js
# Automatic merge failed; fix conflicts and then commit the result.

# 2. See which files are conflicted
git status
# both modified: src/auth.js

# 3. Find all remaining conflict markers (useful for large repos)
grep -r "<<<<<<" .

# 4. Open and edit the conflicted file
#    Decide: keep one version, the other, or combine them
#    Remove all conflict markers (<<<<<<, =======, >>>>>>>)

# 5. Stage the resolved file
git add src/auth.js

# 6. Complete the merge
git commit
# (git pre-fills a merge commit message — accept it or modify)
```

**Try it:**
```bash
bash modules/03-merging/exercises/setup.sh
cd ~/git-training-sandbox/ex03

git merge feature/validation
# --- conflict! ---
cat src/validation.js             # read the conflict markers carefully
# Edit the file to combine both versions, then:
git add src/validation.js
git commit                        # accept the default merge message
git log --oneline --graph
```

---

## 3.4 Choosing a Side Automatically

When you want to keep one version entirely without manual editing:

```bash
git checkout --ours src/auth.js      # keep the current branch's version
git checkout --theirs src/auth.js    # keep the incoming branch's version
git add src/auth.js
```

> **Key concept:** `--ours` and `--theirs` are **swapped during a rebase**. During `git rebase`, "ours" means the branch you're rebasing *onto* (the upstream), and "theirs" means the commits being replayed. This is a common source of confusion — check `git status` carefully during a rebase conflict.

---

## 3.5 Using a Merge Tool

A visual merge tool makes conflict resolution much easier:

```bash
git mergetool                        # opens configured tool for each conflicted file

git config --global merge.tool code  # VS Code
git config --global merge.tool vimdiff
git config --global merge.tool meld
```

Popular tools: VS Code, IntelliJ IDEA, Sourcetree, meld, kdiff3, vimdiff

---

## 3.6 Special Conflict Types

### File Deleted on One Side, Modified on Other

```bash
# git status shows:
# deleted by us:   src/legacy.js
git rm src/legacy.js    # accept the deletion
# OR
git add src/legacy.js   # keep the modified version
git merge --continue
```

### Both Branches Added the Same File

Both branches created a new file at the same path with different content. Edit the file to the desired result, then:
```bash
git add src/newfile.js
git commit
```

### Rename/Rename Conflict

One branch renamed a file to `util.js`, another renamed the same file to `utils.js`. Git will show both files as conflicted. Decide which name to use, delete the other, and stage both.

---

## 3.7 Preventing Conflicts

1. **Keep branches short-lived.** Long-lived branches accumulate divergence.
2. **Pull/rebase from main frequently.** Stay close to the shared state.
3. **Communicate.** If two developers are editing the same area, coordinate.
4. **Break large changes into smaller PRs.** Smaller diffs = fewer collisions.
5. **Enable `git rerere`.** Records resolutions so git can re-apply them automatically:
   ```bash
   git config --global rerere.enabled true
   ```

> **Key concept:** `git rerere` (reuse recorded resolution) remembers how you resolved a conflict and automatically applies the same resolution if the same conflict appears again — especially useful during repeated rebases.

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Conflict markers | `<<<<<<<`, `=======`, `>>>>>>>` delimit the two competing versions |
| Resolution workflow | Edit → remove markers → `git add` → `git commit` |
| `--ours` / `--theirs` | Accept one side entirely (swapped during rebase!) |
| `git mergetool` | Visual resolution — configure with VS Code or another tool |
| `git rerere` | Auto-replay recorded conflict resolutions |

---

## Further Reading

- [Basic Merge Conflicts](https://git-scm.com/book/en/v2/Git-Branching-Basic-Branching-and-Merging#_basic_merge_conflicts) — conflict resolution walkthrough
- [Conflict Markers](https://git-scm.com/docs/git-merge#_how_conflicts_are_presented) — conflict marker documentation
- [rerere](https://git-scm.com/docs/git-rerere) — reuse recorded resolutions

---

**Previous:** [3.2 Three-Way Merge](02-three-way-merge.md) | **Next:** [3.4 Merge Strategies and Exercises](04-merge-strategies.md)

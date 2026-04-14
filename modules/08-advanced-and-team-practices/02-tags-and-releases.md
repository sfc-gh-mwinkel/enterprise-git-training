# Lesson 8.2: Tags and Releases

## Learning Objectives

By the end of this lesson you will be able to:
- Distinguish lightweight tags from annotated tags
- Create, list, push, and delete tags
- Check out a tag safely
- Use `git describe` to produce version strings

---

## Prerequisites

- **Completed:** Lesson 8.1 — Stash

---

## 2.1 Lightweight vs Annotated Tags

### Lightweight Tags

A simple pointer to a commit — no metadata. Suitable for personal markers or temporary references.

```bash
git tag v1.2.0                     # at HEAD
git tag v1.2.0-rc1 abc1234         # at a specific commit
```

### Annotated Tags (Production Releases)

A full git object with tagger name, date, message, and optional GPG signature.

```bash
git tag -a v1.2.0 -m "Release 1.2.0: adds payment module and auth improvements"
git tag -a v1.2.0 abc1234 -m "Release 1.2.0"    # at a specific commit
```

> **Key concept:** Always use annotated tags for official releases. Annotated tags are first-class git objects — they appear in `git describe`, can be signed, and carry metadata. Lightweight tags are just aliases for a commit hash.

---

## 2.2 Managing Tags

```bash
git tag                              # list all tags
git tag -l "v1.*"                    # filter with glob
git tag -l --sort=-version:refname   # sort by version, newest first
git show v1.2.0                      # show tag metadata and the tagged commit
git describe                         # describe HEAD relative to the nearest tag
git describe --tags                  # include lightweight tags
git describe --always                # fall back to hash if no tags
```

**Try it:**
```bash
cd ~/git-training-sandbox/ex07   # or any tagged sandbox repo
git tag -l
git tag -l --sort=-version:refname
git describe
git show v0.1.0
```

---

## 2.3 Pushing Tags

Tags are NOT pushed automatically with `git push`. Push them explicitly:

```bash
git push origin v1.2.0               # push a single tag
git push origin --tags               # push all local tags
git push origin --follow-tags        # push commits AND their reachable annotated tags
```

---

## 2.4 Deleting Tags

```bash
git tag -d v1.2.0                    # delete local tag
git push origin --delete v1.2.0      # delete remote tag
```

---

## 2.5 Checking Out a Tag

```bash
git switch --detach v1.2.0
# WARNING: You are in 'detached HEAD' state.
```

Checking out a tag puts you in detached HEAD. To make fixes for that version:

```bash
git switch -c hotfix/v1.2.1-patch    # create a branch to work on
```

---

## 2.6 `git describe`

`git describe` generates a human-readable version string from the nearest tag:

```bash
git describe
# v1.2.0-3-gabc1234
# Means: 3 commits after v1.2.0, current commit is abc1234
```

Useful in CI/CD to automatically generate version strings for build artifacts.

---

## 2.7 Release Automation

| Tool | What It Does |
|------|-------------|
| **semantic-release** | Reads Conventional Commits, auto-bumps version, generates CHANGELOG, creates tag and GitHub Release |
| **release-please** (Google) | Creates a Release PR; merging it triggers the release |
| **standard-version** | CLI tool for version bump + CHANGELOG + tag |

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| Annotated tags | Full git objects with metadata — always use for releases |
| Tags not auto-pushed | Must push explicitly with `git push origin --tags` |
| `git describe` | Generate a version string from the nearest tag |
| Checkout a tag | Puts you in detached HEAD — create a branch before committing |

---

## Further Reading

- [Tagging](https://git-scm.com/book/en/v2/Git-Basics-Tagging) — complete tagging reference
- [git describe](https://git-scm.com/docs/git-describe) — version string generation

---

**Previous:** [8.1 Stash](01-stash.md) | **Next:** [8.3 Submodules](03-submodules.md)

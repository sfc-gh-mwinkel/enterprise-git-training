# Lesson 7.5: Release Management

## Learning Objectives

By the end of this lesson you will be able to:
- Apply Semantic Versioning to release decisions
- Create lightweight and annotated tags
- Manage a CHANGELOG using Keep a Changelog format
- Run through a complete release checklist

---

## Prerequisites

- **Completed:** Lesson 7.4 — Strategy Comparison

---

## 5.1 Semantic Versioning

Most teams version software using **Semantic Versioning (SemVer)**:

```
MAJOR.MINOR.PATCH
  2  .  3  .  1
```

| Part | When to Increment | Example |
|------|-------------------|---------|
| MAJOR | Breaking change / backward-incompatible API change | `1.x.x` → `2.0.0` |
| MINOR | New backward-compatible feature | `2.2.x` → `2.3.0` |
| PATCH | Bug fix or minor improvement | `2.3.0` → `2.3.1` |

Pre-release identifiers: `1.0.0-alpha.1`, `1.0.0-beta.2`, `1.0.0-rc.1`

> **Key concept:** MAJOR bumps signal to consumers that they need to update their integration. MINOR and PATCH bumps are safe to consume. Never bump MAJOR for bug fixes — that breaks consumer expectations.

---

## 5.2 Git Tags

Tags mark specific commits as significant — typically releases.

### Lightweight Tags (pointer only, no metadata)
```bash
git tag v1.2.0                     # at HEAD
git tag v1.2.0-rc1 abc1234         # at a specific commit
```

### Annotated Tags (recommended for releases)
```bash
git tag -a v1.2.0 -m "Release 1.2.0: adds payment module"
git tag -a v1.2.0 abc1234 -m "Release 1.2.0"    # at a specific commit
```

Annotated tags store: tagger name, date, message — they are full git objects. Always use annotated tags for official releases.

### Managing Tags

```bash
git tag                            # list all tags
git tag -l "v1.*"                  # filter with glob
git tag -l --sort=-version:refname # sort newest first
git show v1.2.0                    # show tag metadata and its commit
git push origin v1.2.0             # push one tag
git push origin --tags             # push all tags
git tag -d v1.2.0                  # delete local tag
git push origin --delete v1.2.0    # delete remote tag
```

> **Key concept:** Tags are NOT pushed automatically with `git push`. Always push tags explicitly: `git push origin --tags` or `git push origin v1.2.0`.

**Try it:**
```bash
cd ~/git-training-sandbox/ex07
git tag -a v0.2.0 -m "Release 0.2.0"
git tag -l
git show v0.2.0
```

---

## 5.3 Changelog Management

Following [Keep a Changelog](https://keepachangelog.com/):

```markdown
# Changelog

## [Unreleased]

## [1.2.0] - 2024-03-15
### Added
- User authentication module
- Token refresh endpoint

### Fixed
- Login validation edge case

### Changed
- Config loading now uses environment variables

## [1.1.0] - 2024-02-01
### Added
- Router class
```

Move the `[Unreleased]` section to a new version heading at each release.

---

## 5.4 Release Checklist

```bash
# 1. Freeze development on the release branch
git switch release/1.2.0

# 2. Run full test suite
npm test

# 3. Update version
echo "1.2.0" > VERSION
# Or for npm: npm version 1.2.0 --no-git-tag-version

# 4. Update CHANGELOG — move [Unreleased] → [1.2.0]
vim CHANGELOG.md

# 5. Commit release prep
git add VERSION CHANGELOG.md
git commit -m "chore: release 1.2.0"

# 6. Merge to main
git switch main
git merge --no-ff release/1.2.0

# 7. Tag
git tag -a v1.2.0 -m "Release 1.2.0"

# 8. Merge back to develop (GitFlow)
git switch develop
git merge --no-ff release/1.2.0

# 9. Push everything
git push origin main develop v1.2.0

# 10. Clean up
git branch -d release/1.2.0
```

---

## 5.5 Release Automation Tools

| Tool | What It Does |
|------|-------------|
| **conventional-changelog** | Generates changelog from Conventional Commit messages |
| **semantic-release** | Auto-bumps version, generates CHANGELOG, creates tag and GitHub Release |
| **release-please** (Google) | Creates a PR that, when merged, performs the release |

---

## Key Takeaways

| Concept | What You Learned |
|---------|-----------------|
| SemVer | MAJOR.MINOR.PATCH — increment based on compatibility impact |
| Annotated tags | Include tagger name, date, message — use for official releases |
| Tags not auto-pushed | Must explicitly push with `git push origin --tags` |
| CHANGELOG | Maintain a human-readable record of changes per version |

---

## Further Reading

- [Semantic Versioning](https://semver.org/) — the complete specification
- [Keep a Changelog](https://keepachangelog.com/) — changelog format
- [semantic-release](https://semantic-release.gitbook.io/semantic-release/) — automated release tooling

---

**Previous:** [7.4 Strategy Comparison](04-strategy-comparison.md) | **Next:** [7.6 Hotfix Workflow and Exercises](06-hotfix-workflow.md)

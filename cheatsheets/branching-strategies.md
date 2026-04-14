# Branching Strategies Cheatsheet

## Quick Comparison

| | GitFlow | GitHub Flow | Trunk-Based Dev |
|---|---|---|---|
| Branches | main, develop, feature/*, release/*, hotfix/* | main, feature/* | main, short-lived/* |
| Feature lifetime | Days–weeks | Days | Hours–2 days |
| Release mechanism | release/* branch | Tag on main | Tag on main |
| Hotfix | hotfix/* from main → both main and develop | Branch from main, PR | Branch from main, PR |
| CI/CD required | No | Recommended | Yes (required) |
| Multi-version support | Yes | Limited | No |
| Merge strategy | `--no-ff` | `--squash` or `--no-ff` | `--squash` or rebase+FF |

---

## GitFlow — Branch Map

```
main:       ----*-----------*-----------*--------*------
                |            \          /hotfix\  /
                |             release/1.1       \/
develop:    ----*-*-*-*-*-*--+----*-*-*-*-*-*--+-----
                 |   |                |
                feat/A feat/B      feat/C
```

### Rules
- `feature/*` branches from `develop` → merges back to `develop`
- `release/*` branches from `develop` → merges to `main` AND `develop`
- `hotfix/*` branches from `main` → merges to `main` AND `develop`
- `main` is ONLY updated via `release/*` or `hotfix/*` merges
- Every merge to `main` is tagged

### Commands

```bash
# Start feature
git switch develop && git switch -c feature/my-feature

# Finish feature
git switch develop
git merge --no-ff feature/my-feature
git branch -d feature/my-feature

# Start release
git switch develop && git switch -c release/2.0.0
# (fix bugs only on this branch)

# Finish release
git switch main
git merge --no-ff release/2.0.0
git tag -a v2.0.0 -m "Release 2.0.0"
git switch develop
git merge --no-ff release/2.0.0
git branch -d release/2.0.0

# Start hotfix
git switch main && git switch -c hotfix/2.0.1

# Finish hotfix
git switch main
git merge --no-ff hotfix/2.0.1
git tag -a v2.0.1 -m "Hotfix 2.0.1"
git switch develop
git merge --no-ff hotfix/2.0.1
git branch -d hotfix/2.0.1
```

---

## GitHub Flow — Branch Map

```
main:   ----*---*---*---*---*---*---  (always deployable)
            |\  |\      |\
            | feat/A    feat/C
            feat/B
```

### Rules
- Every change happens in a feature branch
- Open PR early for feedback
- Merge only when CI is green and approved
- Deploy immediately after merge

### Commands

```bash
git switch main && git pull
git switch -c feature/add-auth
# work, commit, push
git push -u origin feature/add-auth
# (open PR, get review, merge)
git switch main && git pull
git branch -d feature/add-auth
git push origin --delete feature/add-auth
```

---

## Trunk-Based Development — Branch Map

```
main:   -o-o-o-o-o-o-o-o-o-o-o-  (CI/CD deploys every commit)
           /\ /\ /\  /\
          f1 f2 f3  f4   (merged same day)
```

### Rules
- Branches live for hours, max 2 days
- Unfinished features go behind feature flags
- CI must pass before merge
- Fix broken builds within minutes

### Commands

```bash
git switch main && git pull --rebase
git switch -c feature/rate-limit
# work, commit (small and focused)
git fetch origin && git rebase origin/main
git push -u origin feature/rate-limit
# (PR reviewed same day, merged)
```

---

## Decision Guide

```
Does your product maintain multiple
released versions simultaneously?
├── YES:
│   └── Use GitFlow
└── NO:
    └── Do you deploy to production
        more than once per week?
        ├── YES:
        │   └── Do you have CI/CD with
        │       sub-10 min test cycles?
        │       ├── YES: Trunk-Based Dev
        │       └── NO: GitHub Flow
        └── NO:
            └── GitHub Flow
```

---

## Branch Naming Conventions

```
feature/JIRA-123-user-authentication
fix/JIRA-456-login-null-pointer
hotfix/v2.1.1-payment-crash
release/v3.0.0
chore/update-dependencies
docs/api-reference-update
experiment/new-cache-strategy
```

---

## Branch Protection Rules (GitHub/GitLab)

For `main` (all strategies):
```
✓ Require pull request reviews (min: 1)
✓ Require status checks to pass
✓ Require branches to be up to date
✓ Restrict who can push directly
✓ Include administrators
```

For `develop` (GitFlow only):
```
✓ Require status checks
○ Direct push allowed for release/* and hotfix/*
```

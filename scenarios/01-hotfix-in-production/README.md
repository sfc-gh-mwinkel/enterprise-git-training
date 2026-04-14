# Scenario 01 — Hotfix in Production

## Situation

Your team is using GitFlow. Production is running `v2.0.0`, tagged on `main`. The `develop` branch has two in-progress features: a notification module and a token refresh endpoint — neither is ready for production.

A critical incident has been reported: **`processPayment()` crashes when `amount` is 0**, causing payment failures in production. This must be fixed and deployed immediately.

You cannot deploy `develop` — it has untested, incomplete features.

## Setup

```bash
bash scenarios/01-hotfix-in-production/setup.sh
cd ~/git-training-sandbox/scenario01
```

## Your Tasks

1. Create a `hotfix/2.0.1` branch from the `v2.0.0` tag on `main` (NOT from develop)
2. Fix the bug in `src/payment.js` — add a guard for `amount === 0`
3. Bump the version to `2.0.1`
4. Merge to `main` and create the `v2.0.1` tag
5. Merge the hotfix to `develop` so the fix is included in future releases
6. Verify `develop` has both the in-progress features AND the hotfix
7. Delete the `hotfix/2.0.1` branch

## Success Criteria

- [ ] `git tag -l` shows `v2.0.0` and `v2.0.1`
- [ ] `main` at `v2.0.1` contains the fix but NOT the notification module
- [ ] `develop` contains the notification module AND the payment fix
- [ ] No `hotfix/*` branches remain
- [ ] `git log --oneline --graph --all --decorate` clearly shows the hotfix branch lifecycle

## Solution

See [solution.sh](solution.sh)

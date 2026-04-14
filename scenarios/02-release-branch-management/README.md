# Scenario 02 — Release Branch Management

## Situation

Your team uses GitFlow. `develop` now has 4 new features ready for the next release (`v1.4.0`). However, one feature — the cache module — is still experimental and should NOT go to production yet.

A `release/1.4.0` branch was cut from `develop` at the point just before the cache module was added.

## Setup

```bash
bash scenarios/02-release-branch-management/setup.sh
cd ~/git-training-sandbox/scenario02
```

## Your Tasks

1. Inspect the `release/1.4.0` branch — confirm it has `createUser`, `deleteUser`, and `audit` but NOT `cache`
2. Simulate a last-minute QA-found bug: add a guard in `createUser` to prevent empty names
3. Bump the version from `1.3.0` to `1.4.0` in `src/api.js`
4. Merge `release/1.4.0` to `main` and tag `v1.4.0`
5. Merge `release/1.4.0` back to `develop` so the QA fix is included
6. Verify `develop` still has the cache module (it was not in release but should remain in develop)
7. Delete `release/1.4.0`

## Key Concepts Practiced

- GitFlow release branch lifecycle
- Keeping experimental code in develop without shipping it
- Last-minute fixes on release branch propagating back to develop

## Success Criteria

- [ ] `v1.4.0` tag exists on `main`
- [ ] `main` at `v1.4.0` does NOT contain `src/cache.js`
- [ ] `develop` still contains `src/cache.js`
- [ ] The QA bugfix commit is in BOTH `main` and `develop`
- [ ] `release/1.4.0` branch is deleted

## Solution

See [solution.sh](solution.sh)

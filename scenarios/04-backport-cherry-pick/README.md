# Scenario 04 — Backport Cherry Pick

## Situation

A critical security vulnerability was discovered in the crypto module: `hash()` and `encrypt()` do not validate their inputs. A fix has been merged to `main`. 

Two older release lines are still in active use: `release/1.0` (v1.0.0) and `release/2.0` (v2.0.0). Both need the security fix applied immediately, but they should NOT get the new `sign()` feature (not yet tested for those release lines).

## Setup

```bash
bash scenarios/04-backport-cherry-pick/setup.sh
cd ~/git-training-sandbox/scenario04
```

`main` history:
```
feat: add signing function
fix: add input validation to crypto functions (SECURITY)  <-- BACKPORT THIS
feat: add decryption
(v2.0.0 tag)
feat: add encryption
(v1.0.0 tag)
feat: add crypto module
```

## Your Tasks

1. Find the hash of the `fix: add input validation to crypto functions (SECURITY)` commit on `main`
2. Cherry-pick it to `release/1.0` with the `-x` flag
3. Tag `v1.0.1` on `release/1.0`
4. Cherry-pick it to `release/2.0` with the `-x` flag (expect a conflict — resolve it)
5. Tag `v2.0.1` on `release/2.0`
6. Verify neither release branch has the `sign()` function

## Key Concepts Practiced

- Cherry-picking a specific commit to multiple branches
- The `-x` flag for audit trails
- Conflict resolution during a cherry-pick
- Tagging patch releases after a backport

## Success Criteria

- [ ] `release/1.0` has `v1.0.1` tag with the validation fix
- [ ] `release/2.0` has `v2.0.1` tag with the validation fix
- [ ] Both branches' cherry-picked commits contain `(cherry picked from commit ...)`
- [ ] Neither `release/1.0` nor `release/2.0` has the `sign()` function
- [ ] `main` is unchanged

## Solution

See [solution.sh](solution.sh)

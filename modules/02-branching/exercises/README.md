# Module 02 Exercise — Branching

## Goal

Create a feature branch, push it to the remote, confirm tracking is set up, then simulate the full lifecycle through merge and cleanup.

## Setup

```bash
bash modules/02-branching/exercises/setup.sh
```

This leaves you in `~/git-training-sandbox/sandbox-workspace` on the `main` branch.

## Tasks

### Task 1 — Create a Feature Branch

```bash
cd ~/git-training-sandbox/sandbox-workspace
git branch -vv          # see current branches and tracking
git switch -c feature/user-profile
```

Verify you are on the new branch:
```bash
git branch -v
```

---

### Task 2 — Add Commits to Your Branch

Make two changes and commit them separately:

**Commit 1 — Add a user model:**
```bash
# Create src/user.js with some content
cat > src/user.js << 'EOF'
function createUser(name, email) {
  return { id: Date.now(), name, email, createdAt: new Date() };
}
module.exports = { createUser };
EOF
git add src/user.js
git commit -m "feat: add user model"
```

**Commit 2 — Add a test:**
```bash
cat > tests/user.test.js << 'EOF'
const { createUser } = require('../src/user');
const u = createUser('Alice', 'alice@example.com');
console.assert(u.name === 'Alice', 'user has correct name');
console.assert(u.email === 'alice@example.com', 'user has correct email');
console.log('User tests passed.');
EOF
git add tests/user.test.js
git commit -m "test: add user model tests"
```

---

### Task 3 — Push with Tracking

Push to the remote and set up tracking in one command:
```bash
git push -u origin feature/user-profile
```

Confirm the tracking relationship:
```bash
git branch -vv
```

You should see something like:
```
* feature/user-profile abc1234 [origin/feature/user-profile] test: add user model tests
```

---

### Task 4 — Simulate Remote Activity

Simulate a teammate pushing a commit directly to the remote feature branch:
```bash
cd ~/git-training-sandbox/sandbox-origin.git
GIT_DIR=. git --work-tree=/tmp git log --oneline   # just checking
cd ~/git-training-sandbox/sandbox-workspace
```

Instead, we'll use a second clone to simulate this:
```bash
git clone ~/git-training-sandbox/sandbox-origin.git /tmp/teammate-workspace
cd /tmp/teammate-workspace
git config user.name "Teammate"
git config user.email "teammate@example.com"
git switch feature/user-profile
echo "// reviewed" >> src/user.js
git add src/user.js
git commit -m "chore: add review comment"
git push origin feature/user-profile
cd ~/git-training-sandbox/sandbox-workspace
```

Now fetch and see the new commit:
```bash
git fetch origin
git log --oneline feature/user-profile..origin/feature/user-profile
```

Integrate it:
```bash
git pull --rebase
git log --oneline
```

---

### Task 5 — Merge to Main and Clean Up

Switch to main and merge:
```bash
git switch main
git merge --no-ff feature/user-profile -m "feat: merge user-profile feature"
git log --oneline --graph
```

Push main:
```bash
git push origin main
```

Delete the local and remote feature branch:
```bash
git branch -d feature/user-profile
git push origin --delete feature/user-profile
git fetch --prune
git branch -a
```

---

## Success Criteria

- [ ] `git branch -vv` shows `feature/user-profile` with `[origin/feature/user-profile]` tracking
- [ ] `git log --oneline --graph` shows the merge commit
- [ ] `git branch -a` shows no remaining `feature/user-profile` branches (local or remote)

## Solution

See [solution.sh](solution.sh)

# Git Commands Reference

Quick reference for all commands used throughout this curriculum.

---

## Setup and Config

```bash
git config --global user.name "Name"
git config --global user.email "email@example.com"
git config --global init.defaultBranch main
git config --global pull.rebase true
git config --global push.default current
git config --global alias.lg "log --oneline --graph --all --decorate"
git config --list --show-origin
```

---

## Repository

```bash
git init                          # initialize new repo
git init -b main                  # initialize with branch name
git clone <url>                   # clone repo
git clone --recurse-submodules    # clone with submodules
git remote -v                     # list remotes
git remote add origin <url>       # add remote
git remote set-url origin <url>   # change remote URL
```

---

## Staging and Committing

```bash
git status                        # working tree status
git status -s                     # short format
git add <file>                    # stage file
git add .                         # stage all changes
git add -p                        # interactive staging (hunks)
git add -u                        # stage tracked files only
git diff                          # working tree vs staging
git diff --staged                 # staging vs last commit
git commit -m "message"           # commit staged changes
git commit -a -m "message"        # stage tracked + commit
git commit --amend                # amend last commit
git commit --amend --no-edit      # amend, keep message
git commit --allow-empty          # empty commit
```

---

## Viewing History

```bash
git log                           # full log
git log --oneline                 # compact log
git log --oneline --graph --all --decorate  # visual graph
git log -n 5                      # last 5 commits
git log --author="name"           # filter by author
git log --grep="pattern"          # filter by message
git log --since="2 weeks ago"     # time filter
git log -- <file>                 # commits touching a file
git log main..feature             # commits on feature not in main
git show <hash>                   # show a commit
git show HEAD~2                   # show 2 commits back
git show <hash>:<file>            # show file at a commit
git blame <file>                  # line-by-line authorship
git diff <hash1> <hash2>          # diff between commits
git diff main..feature            # diff between branches
```

---

## Branches

```bash
git branch                        # list local branches
git branch -v                     # list with last commit
git branch -a                     # local + remote-tracking
git branch -vv                    # show tracking info
git branch <name>                 # create branch
git switch <name>                 # switch to branch
git switch -c <name>              # create and switch
git switch -                      # switch to previous branch
git branch -d <name>              # delete (safe)
git branch -D <name>              # force delete
git branch -m <old> <new>         # rename branch
git branch --merged main          # branches merged into main
git branch --no-merged main       # not yet merged
```

---

## Remote Operations

```bash
git fetch                         # fetch all remotes
git fetch --prune                 # fetch + prune stale refs
git pull                          # fetch + merge
git pull --rebase                 # fetch + rebase
git push                          # push to tracked remote
git push -u origin <branch>       # push + set tracking
git push origin --delete <branch> # delete remote branch
git push --force-with-lease       # safe force push
git push --tags                   # push all tags
git remote prune origin           # prune stale remote refs
git branch --set-upstream-to=origin/<branch>  # set tracking
```

---

## Merging

```bash
git merge <branch>                # merge (FF if possible)
git merge --no-ff <branch>        # always merge commit
git merge --squash <branch>       # squash to one commit (stage only)
git merge --ff-only <branch>      # fail if not FF
git merge --abort                 # cancel merge
git merge-base main feature       # find common ancestor
```

---

## Rebasing

```bash
git rebase <base>                 # rebase onto base
git rebase main feature           # rebase feature onto main
git rebase -i HEAD~5              # interactive rebase last 5
git rebase -i <hash>              # interactive from hash
git rebase --continue             # continue after resolving
git rebase --skip                 # skip current commit
git rebase --abort                # cancel rebase
git rebase --onto <new> <old> <branch>  # surgical relocation
```

---

## Cherry Picking

```bash
git cherry-pick <hash>            # apply a commit
git cherry-pick -x <hash>         # with source reference in message
git cherry-pick -n <hash>         # apply but don't commit
git cherry-pick <hash1> <hash2>   # multiple commits
git cherry-pick A..B              # range (A excluded)
git cherry-pick A^..B             # range (A included)
git cherry-pick --continue        # after resolving conflict
git cherry-pick --skip            # skip current
git cherry-pick --abort           # cancel
```

---

## Reverting and Recovery

```bash
git revert <hash>                 # new commit undoing hash
git revert --no-edit <hash>       # no editor
git revert -n <hash>              # stage only, no commit
git revert -m 1 <merge-hash>     # revert merge commit
git reset --soft HEAD~1           # move HEAD, keep staged
git reset --mixed HEAD~1          # move HEAD, unstage
git reset --hard HEAD~1           # move HEAD, discard all
git restore --staged <file>       # unstage
git restore <file>                # discard working tree changes
git restore --source=HEAD~2 <file>  # restore from old commit
git reflog                        # show HEAD history
git reflog show <branch>          # show branch ref history
git bisect start/bad/good/run     # binary search regression
```

---

## Stash

```bash
git stash                         # save WIP
git stash push -m "description"   # save with label
git stash push -u                 # include untracked
git stash list                    # list stashes
git stash show -p                 # show diff of latest
git stash pop                     # apply + remove
git stash apply stash@{2}         # apply specific
git stash drop stash@{0}          # remove specific
git stash clear                   # remove all
git stash branch <name>           # create branch from stash
```

---

## Tags

```bash
git tag                           # list tags
git tag -l "v1.*"                 # filter tags
git tag <name>                    # lightweight tag
git tag -a <name> -m "msg"        # annotated tag
git tag -a <name> <hash>          # tag specific commit
git show <tag>                    # show tag details
git push origin <tag>             # push single tag
git push origin --tags            # push all tags
git tag -d <name>                 # delete local tag
git push origin --delete <tag>    # delete remote tag
```

---

## Submodules

```bash
git submodule add <url> <path>    # add submodule
git submodule update --init --recursive  # init after clone
git submodule update --remote     # update to latest remote
git submodule foreach git pull    # run command in all
git submodule status              # show submodule state
git submodule deinit <path>       # remove submodule tracking
git rm <path>                     # remove submodule files
```

---

## Worktrees

```bash
git worktree add <path> <branch>  # add a worktree
git worktree add -b <new> <path>  # create branch + worktree
git worktree list                 # list all worktrees
git worktree remove <path>        # remove worktree
git worktree prune                # clean stale refs
```

---

## Useful Inspection

```bash
git shortlog -sn                  # contributor summary
git describe --tags               # version from nearest tag
git ls-files                      # list tracked files
git ls-remote origin              # list remote refs
git cat-file -t <hash>            # type of git object
git cat-file -p <hash>            # contents of git object
git count-objects -v              # repo size stats
```

---

## Relative Refs Quick Reference

| Ref | Meaning |
|-----|---------|
| `HEAD` | Current commit |
| `HEAD~1` / `HEAD~` | One commit back |
| `HEAD~3` | Three commits back |
| `HEAD^` | First parent |
| `HEAD^2` | Second parent (merge commits) |
| `HEAD@{1}` | Reflog: previous HEAD position |
| `HEAD@{5 minutes ago}` | Reflog: by time |
| `main@{2}` | main branch, 2 moves ago |

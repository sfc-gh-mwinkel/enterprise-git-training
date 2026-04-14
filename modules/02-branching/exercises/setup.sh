#!/usr/bin/env bash
set -euo pipefail

echo "==> Setting up Module 02 exercise"
echo "    Using existing sandbox workspace"

WORKSPACE="$HOME/git-training-sandbox/sandbox-workspace"

if [ ! -d "$WORKSPACE" ]; then
  echo "ERROR: Sandbox workspace not found. Run scripts/init-training.sh first."
  exit 1
fi

cd "$WORKSPACE"
git switch main 2>/dev/null || true
git pull origin main 2>/dev/null || true

echo ""
echo "Ready for Module 02 exercise."
echo "cd $WORKSPACE"
echo "Then follow modules/02-branching/exercises/README.md"

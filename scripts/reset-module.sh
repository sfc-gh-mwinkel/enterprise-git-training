#!/usr/bin/env bash
set -euo pipefail

SANDBOX="$HOME/git-training-sandbox"
ORIGIN="$SANDBOX/sandbox-origin.git"
WORKSPACE="$SANDBOX/sandbox-workspace"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULES_DIR="$SCRIPT_DIR/../modules"

MODULE="${1:-}"

if [ -z "$MODULE" ]; then
  echo "Usage: $0 <module-number>"
  echo "Example: $0 04"
  echo ""
  echo "Available modules:"
  for d in "$MODULES_DIR"/*/; do
    name=$(basename "$d")
    echo "  ${name%%\-*}  ($name)"
  done
  exit 1
fi

PADDED=$(printf "%02d" "$MODULE")

EXERCISE_SETUP=""
for d in "$MODULES_DIR"/${PADDED}-*/; do
  if [ -d "$d" ]; then
    EXERCISE_SETUP="$d/exercises/setup.sh"
    MODULE_NAME=$(basename "$d")
    break
  fi
done

if [ -z "$EXERCISE_SETUP" ] || [ ! -f "$EXERCISE_SETUP" ]; then
  echo "ERROR: No exercise setup script found for module $PADDED"
  echo "Expected: $MODULES_DIR/${PADDED}-*/exercises/setup.sh"
  exit 1
fi

if [ ! -d "$SANDBOX" ]; then
  echo "Sandbox not found. Running init-training.sh first..."
  bash "$SCRIPT_DIR/init-training.sh"
fi

echo "==> Resetting sandbox for module $MODULE_NAME"
echo ""

echo "--> Removing existing workspace"
rm -rf "$WORKSPACE"

echo "--> Resetting bare remote"
rm -rf "$ORIGIN"
git init --bare "$ORIGIN" -b main

echo "--> Re-running base init"
bash "$SCRIPT_DIR/init-training.sh" 2>/dev/null || true

echo "--> Running module exercise setup"
bash "$EXERCISE_SETUP"

echo ""
echo "======================================================"
echo "  Module $PADDED reset complete!"
echo "======================================================"
echo ""
echo "  Open the exercise README:"
echo "  $MODULES_DIR/$MODULE_NAME/exercises/README.md"

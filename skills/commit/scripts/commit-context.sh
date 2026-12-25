#!/usr/bin/env bash
set -euo pipefail

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "error: not inside a git repository" >&2
  exit 1
fi

echo "=== Branch ==="
git rev-parse --abbrev-ref HEAD

echo ""
echo "=== Status ==="
git status --short

echo ""
echo "=== Staged diffstat ==="
git diff --cached --stat || true

echo ""
echo "=== Unstaged diffstat ==="
git diff --stat || true

echo ""
echo "=== Recent commits ==="
git log -n 10 --oneline || true

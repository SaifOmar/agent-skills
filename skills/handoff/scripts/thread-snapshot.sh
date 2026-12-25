#!/usr/bin/env bash
set -euo pipefail

repo_root=$(git rev-parse --show-toplevel 2>/dev/null || true)

echo "=== Timestamp ==="
date -Iseconds

if [[ -n "$repo_root" ]]; then
  echo ""
  echo "=== Suggested Checkpoint Dir ==="
  echo "$repo_root/docs/specs"
  echo ""
  echo "=== Repo ==="
  echo "root:   $repo_root"
  echo "branch: $(git -C "$repo_root" rev-parse --abbrev-ref HEAD)"
  echo "head:   $(git -C "$repo_root" log -1 --oneline 2>/dev/null || echo none)"
  echo ""
  echo "=== Working Tree ==="
  status=$(git -C "$repo_root" status --short)
  if [[ -z "$status" ]]; then
    echo "clean"
  else
    echo "$status"
  fi
  echo ""
  echo "=== Diffstat (HEAD) ==="
  git -C "$repo_root" diff HEAD --stat 2>/dev/null || true
else
  echo ""
  echo "=== Suggested Checkpoint Dir ==="
  echo "$HOME/Documents/agent-docs"
  echo ""
  echo "=== Repo ==="
  echo "not inside a git repository (cwd: $(pwd))"
fi

#!/usr/bin/env bash
set -euo pipefail

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "error: not inside a git repository" >&2
  exit 1
fi

detect_base() {
  if [[ -n "${1:-}" ]]; then
    echo "$1"
    return
  fi
  local ref
  ref=$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null || true)
  if [[ -n "$ref" ]]; then
    echo "$ref"
    return
  fi
  for candidate in origin/main origin/master main master; do
    if git rev-parse --verify --quiet "$candidate" >/dev/null; then
      echo "$candidate"
      return
    fi
  done
  echo "HEAD~1"
}

has_uncommitted=0
if ! git diff --quiet || ! git diff --cached --quiet; then
  has_uncommitted=1
fi

echo "=== Branch: $(git rev-parse --abbrev-ref HEAD) ==="

if [[ "$has_uncommitted" -eq 1 && -z "${1:-}" ]]; then
  echo "Mode: Uncommitted changes (HEAD -> working tree)"
  echo ""
  echo "=== Files Changed (numstat) ==="
  git diff HEAD --numstat
  echo ""
  echo "=== Shortstat ==="
  git diff HEAD --shortstat
else
  base=$(detect_base "${1:-}")
  echo "Mode: Branch diff ($base...HEAD)"
  echo ""
  echo "=== Commits ==="
  git log "$base..HEAD" --oneline || true
  echo ""
  echo "=== Files Changed (numstat) ==="
  git diff "$base...HEAD" --numstat
  echo ""
  echo "=== Shortstat ==="
  git diff "$base...HEAD" --shortstat
fi

untracked=$(git ls-files --others --exclude-standard)
if [[ -n "$untracked" ]]; then
  echo ""
  echo "=== Untracked Files ==="
  echo "$untracked"
fi

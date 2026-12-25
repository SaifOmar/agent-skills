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
    echo "${ref#origin/}"
    return
  fi
  for candidate in main master; do
    if git rev-parse --verify --quiet "origin/$candidate" >/dev/null || git rev-parse --verify --quiet "$candidate" >/dev/null; then
      echo "$candidate"
      return
    fi
  done
  echo "main"
}

branch=$(git rev-parse --abbrev-ref HEAD)
base=$(detect_base "${1:-}")
base_ref="$base"
if git rev-parse --verify --quiet "origin/$base" >/dev/null; then
  base_ref="origin/$base"
fi

echo "=== Branch & Base ==="
echo "head: $branch"
echo "base: $base ($base_ref)"

echo ""
echo "=== Working Tree ==="
dirty=$(git status --short)
if [[ -z "$dirty" ]]; then
  echo "clean"
else
  echo "$dirty"
fi

echo ""
echo "=== Commits Ahead of $base_ref ==="
git log "$base_ref..HEAD" --oneline || true

echo ""
echo "=== Diffstat ($base_ref...HEAD) ==="
git diff "$base_ref...HEAD" --stat || true

echo ""
echo "=== Existing PR ==="
if command -v gh >/dev/null 2>&1; then
  gh pr view --json number,url,state,isDraft,title 2>/dev/null || echo "none"
else
  echo "gh CLI not found"
fi

echo ""
echo "=== Repo PR Template ==="
repo_root=$(git rev-parse --show-toplevel)
found_template=""
for path in \
  ".github/pull_request_template.md" \
  ".github/PULL_REQUEST_TEMPLATE.md" \
  "docs/pull_request_template.md" \
  "PULL_REQUEST_TEMPLATE.md"; do
  if [[ -f "$repo_root/$path" ]]; then
    found_template="$repo_root/$path"
    break
  fi
done

if [[ -n "$found_template" ]]; then
  echo "found: $found_template"
  cat "$found_template"
else
  echo "none"
fi

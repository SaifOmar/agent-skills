#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <worktree-dir> <output-patch-path>" >&2
  exit 1
fi

wt_dir="$1"
out_patch="$2"

if ! git -C "$wt_dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "error: not a git worktree: $wt_dir" >&2
  exit 1
fi

mkdir -p "$(dirname "$out_patch")"

# Capture untracked files too via temporary intent-to-add, then restore index state.
mapfile -t untracked < <(git -C "$wt_dir" ls-files --others --exclude-standard)
if [[ ${#untracked[@]} -gt 0 ]]; then
  git -C "$wt_dir" add -N -- "${untracked[@]}"
fi

git -C "$wt_dir" diff --binary HEAD > "$out_patch"
files=$(git -C "$wt_dir" diff --name-only HEAD | wc -l)

if [[ ${#untracked[@]} -gt 0 ]]; then
  git -C "$wt_dir" reset --quiet -- "${untracked[@]}"
fi

if [[ ! -s "$out_patch" ]]; then
  rm -f "$out_patch"
  echo "No uncommitted changes in $wt_dir (no patch created)."
  exit 0
fi

bytes=$(wc -c < "$out_patch")
echo "Saved patch: $out_patch (${bytes} bytes, ${files} file(s))"
echo "Next worker: git apply '$out_patch'"

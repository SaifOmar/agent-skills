#!/usr/bin/env bash
set -euo pipefail

if ! command -v gh >/dev/null 2>&1; then
  echo "error: gh CLI not found" >&2
  exit 1
fi

pr_ref="${1:-}"

gh_args=()
if [[ -n "$pr_ref" ]]; then
  gh_args+=("$pr_ref")
fi

echo "=== PR Metadata ==="
gh pr view "${gh_args[@]}" --json number,title,author,state,isDraft,baseRefName,headRefName,url,additions,deletions,changedFiles,body \
  --jq '"#\(.number) [\(.state)\(if .isDraft then " / draft" else "" end)] \(.title)\nURL: \(.url)\nAuthor: @\(.author.login)\nBranches: \(.headRefName) -> \(.baseRefName)\nSize: +\(.additions) -\(.deletions) across \(.changedFiles) files\n\n--- Body ---\n\(.body // "(empty)")"'

echo ""
echo "=== CI Checks ==="
gh pr checks "${gh_args[@]}" 2>/dev/null || echo "no checks reported"

echo ""
echo "=== Changed Files ==="
gh pr view "${gh_args[@]}" --json files --jq '.files[] | "\(.path) (+\(.additions) -\(.deletions))"'

echo ""
echo "=== Existing Reviews & Comments ==="
gh pr view "${gh_args[@]}" --json reviews,comments --jq '
  (.reviews[] | "[review:\(.state)] @\(.author.login): \(.body | gsub("\n"; " "))"),
  (.comments[] | "[comment] @\(.author.login): \(.body | gsub("\n"; " "))")
' | sed '/^\[.*\] @.*: $/d' || true

echo ""
echo "=== Diff ==="
gh pr diff "${gh_args[@]}"

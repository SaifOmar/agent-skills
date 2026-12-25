#!/usr/bin/env bash
set -euo pipefail

if ! command -v gh >/dev/null 2>&1; then
  echo "error: gh CLI not found" >&2
  exit 1
fi
if ! command -v jq >/dev/null 2>&1; then
  echo "error: jq not found" >&2
  exit 1
fi

pr_arg="${1:-}"
gh_args=()
if [[ -n "$pr_arg" ]]; then
  gh_args+=("$pr_arg")
fi

pr_info=$(gh pr view "${gh_args[@]}" --json number,url)
pr_number=$(echo "$pr_info" | jq -r '.number')
pr_url=$(echo "$pr_info" | jq -r '.url')

# Extract owner/repo from PR URL (https://github.com/OWNER/REPO/pull/123)
repo_path=$(echo "$pr_url" | sed -E 's|^https?://[^/]+/([^/]+/[^/]+)/pull/[0-9]+.*$|\1|')
owner="${repo_path%%/*}"
name="${repo_path##*/}"

if [[ -z "$owner" || -z "$name" || "$owner" == "$repo_path" ]]; then
  echo "error: could not parse owner/repo from $pr_url" >&2
  exit 1
fi

echo "=== PR #$pr_number ($owner/$name) ==="
echo "$pr_url"
echo ""

query='
query($owner: String!, $name: String!, $number: Int!) {
  repository(owner: $owner, name: $name) {
    pullRequest(number: $number) {
      reviewThreads(first: 100) {
        nodes {
          id
          isResolved
          isOutdated
          path
          line
          originalLine
          comments(first: 50) {
            nodes {
              author { login }
              body
              createdAt
            }
          }
        }
      }
    }
  }
}
'

result=$(gh api graphql \
  -f query="$query" \
  -F owner="$owner" \
  -F name="$name" \
  -F number="$pr_number")

unresolved_count=$(echo "$result" | jq '[.data.repository.pullRequest.reviewThreads.nodes[] | select(.isResolved == false)] | length')

if [[ "$unresolved_count" -eq 0 ]]; then
  echo "No unresolved review threads."
  exit 0
fi

echo "Found $unresolved_count unresolved thread(s):"
echo ""

echo "$result" | jq -r '
  .data.repository.pullRequest.reviewThreads.nodes
  | map(select(.isResolved == false))
  | to_entries[]
  | "[\(.key + 1)] \(.value.path):\(.value.line // .value.originalLine // 0)\(if .value.isOutdated then " (outdated)" else "" end)  [id: \(.value.id)]\n"
    + (.value.comments.nodes
       | map("  @\(.author.login // "ghost"): \(.body | gsub("\r\n"; "\n") | gsub("\n"; "\n    "))")
       | join("\n"))
    + "\n"
'

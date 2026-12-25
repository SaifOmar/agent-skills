---
name: pr
description: >-
  Author a concise, zero-slop GitHub pull request with pre-flight checks and
  verification proof. Use when asked to open, create, draft, or update a
  GitHub PR.
---

# Pull Request Authoring

Create crisp, high-signal GitHub pull requests with zero filler.

## Steps

1. Run [scripts/pr-preflight.sh](./scripts/pr-preflight.sh) (pass a base branch if not using the repo default).
2. Check pre-flight gates:
   - If there are uncommitted changes, stop and clarify whether to commit them first (or use the `commit` skill).
   - Scan the diff for stray debug logs, commented-out code, or accidental changes outside scope.
   - Verify what checks were actually run (tests, typecheck, lint, manual verification). Never claim a check passed unless you observed it run.
3. Draft the PR title and body:
   - **Title:** Plain, outcome-first sentence explaining why the change matters (<= 72 chars), no jargon, no em-dashes. Match repo conventions if it enforces prefixes.
     - Bad: `Negotiate permessage-deflate on the websocket`
     - Good: `Cut websocket frame size by 70% with gzipping`
   - **Body:** If the repo has a PR template (reported by `pr-preflight.sh`), follow it concisely. Otherwise use [resources/pr-template.md](./resources/pr-template.md).
   - Lead with the user-facing problem and fix in plain English — never open with an implementation inventory of added/deleted helper names or file-by-file summaries.
   - In verification, state exact proof run. If no permanent test cleared the repo's bar, write `Tests kept: none` and include the direct proof instead.
   - Include the Linear or GitHub issue link/ID if present in the branch name, commits, or conversation.
   - Before submitting, scrub the title, body, quotes, and attachments for secrets or private details.
4. Push the branch and create/update the PR with `gh`:
   - New PR: `gh pr create --base <base> --title "<title>" --body-file <file>` (add `--draft` when requested or when work is still in progress).
   - If `gh pr create` fails on GitHub GraphQL rate limits, fall back to REST: `gh api repos/<owner>/<repo>/pulls -f title="<title>" -f head="<branch>" -f base="<base>" -F body=@<file>`.
   - Existing PR: `gh pr edit --title "<title>" --body-file <file>`.
   - Return the PR URL.

---
name: address-review
description: >-
  Fetch unresolved GitHub PR review threads, triage each comment critically,
  apply minimal verified fixes, and draft concise replies. Use when asked to
  address, fix, or respond to PR review comments.
---

# Address PR Review Comments

Triage unresolved GitHub PR review threads critically, apply minimal verified fixes, and draft plain replies without blind sycophancy.

## Steps

1. Run [scripts/unresolved-threads.sh](./scripts/unresolved-threads.sh) (pass a PR number if not on the PR's branch) to fetch only unresolved review threads with file and line context.
2. Read the surrounding code for each thread and triage it honestly:
   - **Freshness & bot skepticism:** Skip comments superseded by commits newer than the comment, and verify every automated bot finding (e.g. CodeRabbit) against real code before changing anything.
   - **Fix:** Valid bug, edge case, or genuine improvement (prefer deleting or narrowing code over adding helpers or options).
   - **Clarify:** Question or misunderstanding that needs explanation rather than a code change.
   - **Push back:** Suggestion is incorrect, breaks an invariant, or adds unnecessary complexity. Explain why with concrete evidence instead of blindly agreeing.
3. If any thread is ambiguous or calls for pushback, present your triage table first and confirm before editing. For clear **Fix** items, apply minimal, straightforward edits (respecting `saif-rules`).
   - **Diff-growth circuit breaker:** If review fixes start growing the PR meaningfully, stop immediately and check with the user before making further changes.
4. Run the relevant tests/checks to verify your fixes.
5. Present a short summary of each thread: action taken (`Fixed` / `Clarify` / `Push back`), files changed, verification run, and a concise plain-spoken draft reply per thread.
6. **Never** post replies, resolve threads, commit, or push unless explicitly asked. When explicitly asked to post, scrub secrets/private details first and resolve a thread only *after* its reply posts successfully.

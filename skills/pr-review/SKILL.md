---
name: pr-review
description: >-
  Adversarially review a GitHub PR or local branch for correctness bugs,
  unverified performance claims, edge cases, and missing improvements. Use when
  asked to review a PR, self-review a branch, or audit a diff before merging.
---

# Adversarial PR Review

Adversarially review a PR or local branch. Actively try to falsify correctness and performance claims rather than summarizing or praising the diff.

## Model Escalation & Post-Review Fixes (Default)

- If you are **not** already running on `gemini-4-neon` with `thought_level: "high"` (for example, you are orchestrating on Neon Med or another model), delegate this review as a **single** read-only `delegate_task` (`providerInstanceId: "antigravity"`, `model: "gemini-4-neon"`, `options: { thought_level: "high" }`, `role: "review"`, `isolation: "shared"`) unless the user explicitly asked to run it on another model.
- If you are already running on `gemini-4-neon` (`high`), run the review directly in 1 pass (do not spawn a redundant child).
- **The reviewer is strictly read-only.** If the user approves fixes afterward: fix small 1–2 file edits directly on Neon Med; for 3+ files or new test suites, load `free-provider-orchestration` and delegate to a free worker using the reviewer's exact `file:line` findings.
- Keep the final summary concise and easy to scan (verdict, real findings with `file:line`, what was verified fine, and a brief checks summary).

## Steps

1. Gather context:
   - **GitHub PR:** Run [scripts/fetch-pr.sh](./scripts/fetch-pr.sh) with the PR number or URL (or no argument for the current branch's PR).
   - **Local branch (no PR yet):** Inspect `git diff <base>...HEAD` plus any uncommitted changes.
2. Review adversarially in a **single focused pass** (do not start multi-round delegate review loops unless explicitly asked) across these axes:
   - **Correctness & edge cases:** boundary conditions, error paths, state transitions, concurrency/races, auth/security boundaries, data integrity, backwards compatibility.
   - **Performance claims:** verify any stated performance claims; flag unverified claims or regressions (hot-path allocations, N+1 queries, unnecessary I/O).
   - **Dynamic checks:** when the code is available locally, run tests, targeted edge-case checks, or repros instead of relying only on static reading.
   - **Missing improvements:** simpler designs, missing invariants, or gaps in test coverage (only ask for a test if you name a realistic regression existing checks miss).
   - **Bot skepticism & freshness:** if reviewing a PR with existing bot comments, ignore comments older than the latest push and verify every bot claim against the actual code before repeating it.
   - **Skip noise:** ignore formatting, import order, and style nits that a linter should own.
3. Produce a concise report using [resources/review-report.md](./resources/review-report.md). Cite `file:line` for every finding. If the change is solid and has no meaningful issues, say so plainly.
4. **Never** submit a GitHub review (`gh pr review`) or post comments unless the user explicitly asks you to. If asked to post, scrub secrets/private details first.

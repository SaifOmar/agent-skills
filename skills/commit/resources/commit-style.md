# Commit Message Style

Write commit messages so a human reading `git log` understands what changed and why in seconds.

## Rules

- **Subject line:** Plain imperative sentence, ~50–72 chars, no trailing period.
- **Voice:** Simple, direct, human-friendly. No jargon, no semicolons, no em-dashes, no buzzwords.
- **Body (when the why is not obvious):** 1–3 short sentences explaining the problem and why this approach was chosen.
- **Benchmarks:** Include numbers only if they were already run as part of the work.
- **References:** Mention related Linear/GitHub issue IDs when helpful.
- **Hard bans:** No `Co-Authored-By`, no AI attribution, no file-by-file changelog restating the diff.

## Examples

Good:
```text
Stop retrying requests after the client disconnects

Previously the worker kept retrying failed upstream calls even when the
caller had already closed the connection. Check the abort signal before
scheduling the next backoff delay so cancelled requests exit right away.

Fixes ENG-412
```

Good (small change, subject only):
```text
Skip empty lines when parsing env files
```

Bad:
```text
feat(worker): implement robust cancellation-aware retry orchestration — prevents wasted cycles; enhances resilience

- Updated src/worker.ts to check signal.aborted
- Added unit test in src/worker.test.ts

Co-Authored-By: AI Assistant
```

---
name: walkthrough
description: >-
  Summarize or walk through uncommitted or branch changes grouped by data flow,
  entrypoints, and risk rather than alphabetical file order so the user
  understands changes quickly without a long file list. Use when asked "what
  are the changes in this repo", or asked to walk through, explain, summarize,
  or tour a diff or worker output.
---

# Diff Walkthrough (Anti-Black-Box Tour)

Help the user build an accurate mental model of code changes (especially changes implemented by delegated workers) in under 2 minutes.

## Steps

1. Run [scripts/diff-map.sh](./scripts/diff-map.sh) (pass a base ref if reviewing branch commits instead of uncommitted work) to see changed files, net line counts, and commit list.
2. Read the actual diff (`git diff HEAD` or `git diff <base>...HEAD`) and group changes by **theme and conceptual flow**, NOT alphabetical file order:
   1. **High-level mental model** (2–3 sentences: what changed overall and why).
   2. **Walkthrough by flow / theme** (e.g., *Entrypoint / Route → Core Logic → DB / State → UI / Output*), citing only the key `file:line` references — **never dump an exhaustive list of every touched file** unless the user asks for one.
   3. **Side effects & risk spots** — DB schema/queries, auth/permissions, concurrency/state transitions, external I/O, or subtle assumptions worth double-checking.
   4. **Tests & what is NOT covered** — 1–2 lines on what tests prove and any obvious gap.
3. Keep it brief and scannable. Never recite boilerplate or formatting-only edits file by file.

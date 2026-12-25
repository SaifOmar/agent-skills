---
name: walkthrough
description: >-
  Walk through an uncommitted or branch diff grouped by data flow, entrypoints,
  and risk rather than alphabetical file order so the user understands every
  change before committing or merging. Use when asked to walk through, explain,
  or tour a diff or worker output.
---

# Diff Walkthrough (Anti-Black-Box Tour)

Help the user build an accurate mental model of code changes (especially changes implemented by delegated workers) in under 2 minutes.

## Steps

1. Run [scripts/diff-map.sh](./scripts/diff-map.sh) (pass a base ref if reviewing branch commits instead of uncommitted work) to see changed files, net line counts, and commit list.
2. Read the actual diff (`git diff HEAD` or `git diff <base>...HEAD`) and group changes by **conceptual flow**, NOT alphabetical file order:
   1. **High-level mental model** (2–3 sentences: what problem it solves and how data/control flows now).
   2. **Walkthrough by flow / subsystem** (e.g., *Entrypoint / Route → Core Logic → DB / State → UI / Output*), citing exact `file:line` references and explaining **why** each piece exists.
   3. **Side effects & risk spots** — DB schema/queries, auth/permissions, concurrency/state transitions, external I/O, or subtle assumptions worth double-checking.
   4. **Tests & what is NOT covered** — what the tests actually prove and any untested gaps.
3. Keep it crisp and scannable. Never recite every line of boilerplate — focus on the parts a human needs in their head before saying "commit" or "merge".

---
name: simplify
description: >-
  Run a simplification pass over the current diff to reduce complexity and
  produce net less code. Use after implementing a feature or fix, before
  committing, or when asked to simplify or clean up a diff.
---

# Simplify

Do a focused simplification pass over the current diff with the goal of **net less code** and simpler control flow.

## Steps

1. Inspect the diff scope by running [scripts/diff-stats.sh](./scripts/diff-stats.sh) (pass a base ref if needed).
2. Read the actual diff (`git diff` for uncommitted work, or `git diff <base>...HEAD` for branch work).
3. Look specifically for simplification opportunities that reduce code without losing correctness:
   - Overdefensive validations already asserted ahead of time or that produce acceptable errors downstream
   - Overly generalized functions, premature abstractions, or small one-time-use helpers
   - Redundant or low-value tests
   - Unnecessary comments or dead code introduced in the diff
4. **Escape hatch:** There may be no worthwhile simplifications. If so, say so directly and do not touch the code.
5. Do not refactor unrelated code outside the diff.
6. If you make changes, run the relevant tests/checks to confirm behavior is unchanged, then report what was removed and the before/after net line delta.

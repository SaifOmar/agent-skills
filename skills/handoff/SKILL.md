---
name: handoff
description: >-
  Pack the current conversation and repository state into a durable checkpoint
  file so you can start a fresh 0-token thread and continue cleanly without
  compaction loss. Use when asked to hand off, checkpoint, or pack this thread
  for a fresh session.
---

# Fresh-Thread Handoff Checkpoint

Save a crisp, self-contained checkpoint so a brand-new thread can pick up with zero wasted context.

## Steps

1. Run [scripts/thread-snapshot.sh](./scripts/thread-snapshot.sh) to capture exact git branch, HEAD commit, working tree status, diffstat, and default save path (`<repo>/docs/specs/` inside a repo, or `~/Documents/agent-docs/` outside one).
2. Choose a short slug (e.g. `handoff-auth-refactor.md`) and write the checkpoint using [resources/handoff-checkpoint.md](./resources/handoff-checkpoint.md):
   - **Goal & Current State:** 2 sentences on what we are doing and exactly where we stopped.
   - **Locked Decisions:** Every decision settled so the next thread does not re-litigate or re-derive them.
   - **Completed vs. Remaining:** Concrete checklist with exact file paths.
   - **Verification State:** Which tests/checks already passed and which still need to run.
   - **Exact Next Step:** The very first action the new thread should take.
3. Keep it tight (aim for <1 page) — zero chat recap, zero dead ends.
4. Reply with the clickable checkpoint file path and a 1-line starter prompt the user can paste into the new thread (e.g. `"Read <path> and continue from the next step."`).

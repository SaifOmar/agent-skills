---
name: thread-import
description: >-
  Find a past T3 Code thread, read it, and extract only the locked decisions,
  file paths, findings, and snippets into the current thread or repo docs
  without pulling in full chat bloat. Use when asked to import context, pull
  decisions, or grab notes from another thread.
---

# Thread Import (Cross-Thread Context Distillation)

Bring only the high-signal conclusions from another T3 Code thread into the current session — never dump raw conversation history.

## Steps

1. **Locate the source thread:**
   - If the user gave a thread ID, use it directly.
   - Otherwise call `t3_thread_list` (search/filter by topic or project) and identify the matching thread. If ambiguous, list the top 2–3 matches with their `link` and ask which one.
2. **Read the source thread** using `t3_thread_read` (never read raw transcript files).
3. **Verify against live code** if any file paths or symbols are referenced (`git status`, quick file check) so stale conclusions from an older thread are flagged clearly.
4. **Distill into a compact import** using [resources/import-template.md](./resources/import-template.md):
   - Cite the source thread by its exact `link` verbatim.
   - Keep only locked decisions, key file paths/symbols, verified findings/commands, and open items.
   - Strip dead ends, tool chatter, and conversational filler.
5. **Save only if requested (or when handing off to workers):**
   - Inside a git repo → `<repo>/docs/specs/thread-<slug>.md`
   - Outside a git repo → `~/Documents/agent-docs/thread-<slug>.md`
   - Otherwise present the concise summary directly in chat and proceed with the user's task.

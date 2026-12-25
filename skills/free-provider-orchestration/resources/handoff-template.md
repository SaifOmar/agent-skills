# Task Handoff: <Short Title>

## Goal
1-2 sentences describing the exact outcome needed.

## Scope & Files
- Target files to read/edit:
  - `path/to/file`
- Out of scope:
  - Do not touch unrelated files or refactor outside scope.

## Requirements
- Concrete requirement 1
- Concrete requirement 2

## Verification
- Exact command(s) to run before finishing (or run `verify` skill's `detect-checks.sh`).

## Worker Rules
- Follow `saif-rules` (minimal, straightforward changes, no unsolicited comments or overengineering).
- Leave all changes **unstaged** and **never commit or push**.
- Write any detailed notes, findings, or partial progress to `<notes-path>` (e.g. `/tmp/handoffs/<slug>-notes.md`).
- Reply to the orchestrator in **3 lines max**:
  1. Status (`done` / `partial` / `blocked`)
  2. Files changed
  3. Exact verification command(s) run and pass/fail result

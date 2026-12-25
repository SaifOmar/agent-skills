---
name: pull-doc
description: >-
  Pull a Google Doc (such as a Gemini web/mobile chat exported via "Export to
  Docs") into the current repo's docs/specs/ folder as clean Markdown with
  extracted images and self-aware metadata. Use when the user asks to grab,
  pull, import, or read a Google Doc or Gemini webchat spec from Drive.
---

# Pull Google Doc (Gemini Webchat → Repo Spec)

Import a Google Doc exported from Gemini web/mobile into the repo's durable docs (never `/tmp`), extracting any embedded images into local files so they do not bloat context.

## Steps

1. Decide which doc to pull:
   - **"latest" / "my latest Google Doc":** run `./scripts/pull-doc.sh --latest`
   - **Named doc (e.g. "Todo App Spec"):** run `./scripts/pull-doc.sh "<title query>"`
   - **Unsure which doc:** run `./scripts/pull-doc.sh --list` first and ask/confirm.
   - Optional flags: `--folder <drive-subdir>` (defaults to Drive root where Gemini "Export to Docs" saves), `--out <dir>` (overrides default `<repo>/docs/specs` or `~/Documents/agent-docs`).
2. Read the saved `.md` file (and inspect any extracted images in `assets/<slug>/` if visual/UI notes are present).
3. **Check timestamp & resolve conflicts with live code:**
   - Compare the spec's `doc_modified` / `packed_at` timestamp against recent repo changes (`git log --since="<doc_modified>" --oneline` + any uncommitted `git diff`).
   - Remember Gemini webchat cannot see the live codebase, and the user may have changed code on the fly (either intentionally or experimentally).
   - Check the spec's **Verify Against Codebase** items against actual files, types, and contracts.
   - **Conflict rule:** If the spec contradicts live code (especially code changed after the spec's timestamp), **never silently revert newer code AND never silently ignore the spec**:
     1. Verify both sides against the real code/commits.
     2. Present the conflict concisely (spec claim + timestamp vs. live code + commit/mtime) with a 1-line recommendation, and **ask the user which to keep** (keep newer code, apply spec, or merge both).
     3. Continue non-conflicting work if safe, or wait for their pick before touching the conflicting area.
4. Summarize the imported spec path, extracted assets, and any codebase/timestamp conflicts in 3–4 lines, then proceed with whatever the user asked (using the spec's concrete details directly without re-deriving work already solved in the spec).
5. Note: `rclone` uses a **read-only** `gdrive:` remote, so Drive files are never modified or deleted.

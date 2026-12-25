---
name: repo-map
description: >-
  Scan a repository deterministically to map its structure, entrypoints,
  database/migrations, routes, and real test/lint commands, then produce a crisp
  1-page cheat sheet or AGENTS.md. Use when onboarding to a repo or creating/
  updating AGENTS.md.
---

# Repo Map & Onboarding Cheat Sheet

Orient yourself (and future workers) in one deterministic pass instead of burning 10 exploratory tool calls.

## Steps

1. Run [scripts/scan-repo.sh](./scripts/scan-repo.sh) (pass a path if targeting a subdirectory) to gather top-level layout, stack manifests, entrypoints, DB/migration directories, existing `AGENTS.md`/`README.md`, and check commands.
2. Read only the key config/entrypoint files flagged by the scan (e.g., `go.mod`, `composer.json`, `package.json`, main router/entrypoint, DB config/migrations) — do not crawl the whole codebase blindly.
3. Produce a concise **1-page repo map** using [resources/agents-md-template.md](./resources/agents-md-template.md):
   - Stack & architecture (2–3 lines)
   - Key directories & entrypoints
   - Database / schema / migrations location
   - Real build, test, typecheck, and lint commands
   - Non-obvious footguns or repo invariants
4. **Never** write or overwrite `AGENTS.md` unless the user asked to create or update it — otherwise output the map directly in chat.

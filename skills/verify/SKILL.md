---
name: verify
description: >-
  Detect and run the repository's real tests, typechecks, linters, and builds
  as a proof-of-work gate before claiming a task is done. Use before finishing
  implementation, after fixes, or when asked to verify changes.
---

# Verify Before Done

Never claim a change works without running concrete verification.

## Steps

1. Run [scripts/detect-checks.sh](./scripts/detect-checks.sh) (pass a subdirectory if working inside a monorepo package) to discover the repo's real test, lint, typecheck, and build commands.
2. Run checks from fastest/narrowest to broadest:
   - Targeted tests for the files/packages you touched first.
   - Typecheck / static analysis (`go vet`, `phpstan`/`psalm`, `tsc --noEmit`).
   - Linter / formatter check if configured (`pint --test`, `eslint`, `biome`, `golangci-lint`).
   - Full affected test suite (add `-race` for Go concurrency/shared-state changes) and build if relevant.
3. If database migrations or queries were touched:
   - Run the migration/test DB checks available in the project.
   - Verify rollback or idempotency where applicable.
4. Check `git status --short` and `git diff --stat` to confirm no stray debug prints, temp files, or unrelated edits remain.
5. Report the **exact commands run** and their observed outcomes. If a check could not run (missing service, DB, or credentials), state that explicitly instead of guessing.

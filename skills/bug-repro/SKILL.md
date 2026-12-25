---
name: bug-repro
description: >-
  Enforce a strict reproduce-first debugging workflow: build a minimal failing
  test or repro script before editing production code, isolate root cause, apply
  the smallest fix, and keep a regression test. Use when debugging bugs,
  investigating crashes, or fixing broken behavior.
---

# Reproduce First, Fix Second

Never edit production code to "try fixes" until the bug is reproduced deterministically.

## Steps

1. **Gather exact evidence first:** error message, stack trace, failing inputs, environment, and recent changes (`git log -n 10 --oneline`, `git diff`).
2. **Write a minimal failing reproduction BEFORE editing production code:**
   - Prefer a focused failing test in the repo's real test runner (`go test`, Pest/PHPUnit, Vitest/Playwright, or a real test DB query) — or a standalone minimal repro script when a test harness doesn't fit.
   - Run it and **observe it fail with the exact bug** (if it passes, your repro doesn't match the bug yet — do not guess-edit).
3. **Isolate the root cause:** trace the actual failing execution path rather than patching symptoms. Keep brief hypothesis/findings notes (see [resources/repro-notes.md](./resources/repro-notes.md) for tricky bugs).
4. **Apply the smallest fix** (following `saif-rules`).
5. **Verify the fix:**
   - Re-run the reproduction and confirm it now passes.
   - Run the broader affected test/check suite (`verify` skill; include `-race` for Go concurrency bugs).
   - Keep the failing repro as a permanent regression test if it clears the repo's testing bar; otherwise delete temporary scratch repro scripts before finishing.
6. Report: root cause (`file:line`), exact repro command (before fail → after pass), minimal fix applied, and whether a regression test was kept.

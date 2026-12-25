---
name: high-signal-tests
description: >-
  Write minimal, behavior-focused tests for Go, PHP, React/TS, and database
  code without redundant assertions or mock-heavy fluff. Use when adding tests,
  writing regression tests, or reviewing test quality.
---

# High-Signal Tests

Write tests that catch real regressions and survive harmless refactors.

## Steps

1. Run [scripts/detect-test-setup.sh](./scripts/detect-test-setup.sh) to see the repo's test framework, config, and existing test file patterns.
2. Read 1–2 nearby tests in the same area so you match the repo's exact style, factories, and helpers.
3. Choose **only high-value test cases**:
   - Core behavior, public contracts, and state transitions
   - Real edge cases and boundary conditions
   - Error handling, auth/permission boundaries, and data integrity
   - Exact bug regression cases (verify the test fails before the fix when possible)
4. **Explicitly avoid test slop:**
   - Testing mocks instead of real behavior
   - Asserting private implementation details, call counts, or internal state
   - Duplicating cases that execute the exact same branch
   - Testing language/framework guarantees or trivial getters
5. Follow the stack idioms in [resources/stack-patterns.md](./resources/stack-patterns.md) (Go, PHP, React, DB).
6. Run the new tests (and `-race` for Go when relevant) and confirm they pass cleanly and deterministically.

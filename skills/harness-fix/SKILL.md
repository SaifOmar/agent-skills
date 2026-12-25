---
name: harness-fix
description: >-
  Turn a bug, repeated PR review comment, or agent mistake into the smallest
  permanent engineering guard (test, linter rule, DB constraint, script, skill
  update, or AGENTS.md rule). Use after a painful fix or recurring mistake so
  it cannot happen again.
---

# Harness Fix (Compounding Memory)

Turn a failure mode into the smallest permanent guard so neither you nor an agent hits the same rake twice.

## Steps

1. **Pinpoint the root failure mode** — why did this bug or mistake happen, and why did existing checks fail to catch it?
2. **Check existing guards first** (`AGENTS.md`, `GEMINI.md`, linters/CI, skills) so you do not duplicate or contradict an existing rule.
3. **Choose the strongest, lowest-maintenance guard** (prefer deterministic checks over prose):
   1. **Compile/type/schema check (best):** Go/TS type, PHPStan level/rule, DB constraint (`NOT NULL`, `UNIQUE`, foreign key, `CHECK`).
   2. **Automated check:** regression test, linter rule (`golangci-lint`, `phpstan`, `eslint`/`biome`), or CI/helper script.
   3. **Skill/template tweak:** add a missing pre-flight step or check to a workflow skill.
   4. **`AGENTS.md` / `GEMINI.md` rule (last resort):** 1–3 concrete lines naming the exact repo invariant or footgun. Never dump a long narrative into `AGENTS.md`.
4. **Apply the smallest change** that permanently blocks the failure mode.
5. **Verify the guard works** (confirm the test/linter/check actually triggers on the bad case and passes on the fixed case) and summarize what was added and why.

---
name: rfc
description: >-
  Write a concise 1-page design brief before implementing non-trivial features,
  refactors, or database/API changes. Use when planning architecture, comparing
  tradeoffs, or designing schema and contract changes before coding.
---

# 1-Page Design Brief (RFC)

Force clarity on tradeoffs, data model impact, and failure modes **before** writing code.

## Steps

1. Inspect the relevant code, database schema/migrations, and API/UI boundaries first so the design reflects reality, not guesses.
2. Draft the brief using [resources/rfc-template.md](./resources/rfc-template.md).
3. Keep it tight (~1 page):
   - Concrete **Problem & Goals** and explicit **Non-goals**.
   - **2–3 real options** with honest tradeoffs, ending with a clear recommendation (do not invent strawman options).
   - **Data / DB & Contract impact**: schema changes, indexes, migration safety (locks, backfill, zero-downtime/rollback), and API/React UI contract changes.
   - **Failure modes & edge cases**: partial failures, retries, concurrency, backwards compatibility.
   - **Verification & rollout plan**: exact checks that prove it works.
4. Present the brief and wait for alignment before implementing.

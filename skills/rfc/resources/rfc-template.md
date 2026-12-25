# RFC: <Short Title>

## Problem & Goal
2–3 sentences on what is broken or needed, and the measurable outcome.

## Non-Goals
- Explicitly list what this change will NOT solve or touch.

## Options Considered
1. **Option A (Recommended):** Short description.
   - Pros: ...
   - Cons / risks: ...
2. **Option B:** Short description.
   - Pros: ...
   - Cons / risks: ...

## Proposed Design
Concise walkthrough of the chosen approach and exact files/modules affected.

## Data Model, Migrations & API Impact
*(Omit subsections that do not apply)*
- **DB schema / indexes:** Columns, constraints, indexes, expected query pattern.
- **Migration safety:** Lock risk, backfill strategy, expand/contract or rollback plan.
- **API / UI contract:** Endpoint payloads, error codes, backwards compatibility with React frontend.

## Failure Modes & Edge Cases
- What fails if a step times out, retries, runs concurrently, or receives bad input?

## Verification Plan
- Exact unit, integration/DB, UI, or benchmark checks to prove correctness before merge.

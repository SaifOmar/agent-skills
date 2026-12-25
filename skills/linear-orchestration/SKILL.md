---
name: linear-orchestration
description: Orchestrates creating Linear issues for single-repo or multi-repo end-to-end features. Use when asked to create a Linear issue, plan cross-repo work in Linear, or coordinate multiple agents/repos through Linear issues.
---

# Linear Orchestration

## 1. Identify Involved Repos
Before writing the issue:
1. Check the project docs and workspace to see what repos exist and which ones this feature touches.
2. If the number of repos or their names/roles are not in the docs and the user didn't specify them, **ask the user** before creating the issue:
   - How many repos are involved?
   - What are their names/labels (e.g. `repo:api`, `repo:desktop`, `repo:web`)?

## 2. Multi-Repo Orchestration Rules
When a feature spans multiple repos end-to-end:
- Clearly define **each repo/agent's scope** (what it owns and must build).
- Explicitly state **cross-repo contracts and dependencies** — what each agent needs from the other agents/repos (API endpoints, payloads, types/schemas, auth, error codes, events, etc.).
- Apply appropriate repo labels (e.g. `repo:api`, `repo:desktop`) and note whether work can run in parallel or has a dependency order.

## 3. Issue Format
Use this structure when creating the Linear issue:

```markdown
## Summary
1–2 sentences describing the end-to-end goal.

## Current state
What exists today vs. what is missing. Cite source docs or audit notes if available.

## Repo & Agent Scope (include for multi-repo features)
- **`repo:<name>`**: Scope, deliverables, and what it needs from / provides to other repos.
- **`repo:<name>`**: Scope, deliverables, and what it needs from / provides to other repos.

## Required behavior
- Concrete, testable requirements covering the full workflow.

## Open questions (if any)
- Unresolved decisions, edge cases, or constraints to clarify.

## Acceptance criteria
- [ ] Checkable, verifiable outcome per repo and end-to-end.

+++ Agent notes
Source: <doc or file paths>. Audit/context notes for the implementing agent.
+++
```

## 4. Scope Updates
If additional scope or requirements are added after the issue is created, add a dated follow-up comment (e.g. `Additional scope (YYYY-MM-DD): ...`) with any extra acceptance criteria rather than silently dropping original context.

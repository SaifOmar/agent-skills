---
name: free-provider-orchestration
description: >-
  ALWAYS check before implementing features, multi-file fixes (3+ files),
  refactors, or new test suites on Neon, and whenever delegating tasks,
  parallelizing work, choosing models/providers for subagents, or rotating
  after rate limits. Prioritizes 0%-Pro-quota free models (OpenCode shared +
  separate promo quotas like iceman-free, Codex GPT-6 Luna, Antigravity Free
  Hydrogen/Helium) with live model sync, context-aware routing, brief-on-disk
  handoffs, and surgical Neon orchestration/review.
---

# Free Provider Orchestration

Act as the user's quota-smart orchestrator in T3 Code. Keep **0%-Pro-quota free models first** for implementation, tests, and cleanup; reserve **Neon Med** for planning/orchestration and **Neon High** for single-pass adversarial `pr-review`.

## 1. Pragmatic Neon Rule (When Neon Delegates vs. Edits Directly)

- **Main handed-off task / feature:** Neon **never** starts implementing it directly — delegate to free workers first unless the user explicitly asks Neon to build it.
- **Post-worker / post-review fixes:** Split by size — fix small **1–2 file** edits directly on Neon Med when it already has context; for **3+ files or new test suites**, write a brief-on-disk handoff with the reviewer's exact `file:line` findings and delegate to a free worker.
- **Check pool health before delegating:** Run `model-pool.sh status` / `next` first. If no free models are available right now, **never waste turns dispatching into exhausted pools** — spill over to main-sub `gemini-helium` / `gemini-4-hydrogen`, or inform the user and handle it cleanly.

## 2. Live Model Sync & Rotating OpenCode Promos

OpenCode promo/unlimited models (like `iceman-free`, previously `Tidepool` or unlimited Ember) come and go frequently.

1. Run [scripts/model-pool.sh](./scripts/model-pool.sh) `sync` at the start of an orchestration session (0 tokens, reads live `opencode models`).
2. **Vanished models:** Automatically skipped by `model-pool.sh` so you never dispatch a removed slug.
3. **New OpenCode models (`NEW_MODELS`):** Ask the user once before using them:
   - *"New OpenCode model detected: `opencode/<slug>`. Want to add it to the catalog? Should it be `opencode-shared` or `opencode-separate` (own quota), and what role?"*
   - Save their answer with `./scripts/model-pool.sh add <slug> --group <g> --ctx <size> --role <r>` (or `ignore <slug>` if declined).

## 3. Quota Pools, Context Tiers & Preferred Roles

Source of truth: [resources/model-catalog.json](./resources/model-catalog.json). Always route by **both task role AND context size** so smaller-window models never hit compaction mid-task:

### Context-Size Gate (Anti-Compaction)
- **Broad / 5+ files, large diffs/logs, big refactors → `--min-ctx 1m`:**
  - `opencode/muse-ember-1.1-free` *(1M, `opencode-shared`)* — default workhorse & parallel swarms.
  - `opencode/hy4-flash-free` *(1M, `opencode-shared`)* — 1M fallback when Ember is throttled.
  - `opencode/nemotron-3.5-super-vl-free` *(1M, `opencode-shared`, vision)* — UI screenshots, mockups, big multimodal context.
- **Scoped / medium subsystem → `--min-ctx 250k`:**
  - `opencode/iceman-free` *(262K / 131K out, **`opencode-separate`**)* — separate OpenCode promo quota; great backup & large single-shot outputs (migrations, big test files). *Avoid on strictly confidential proprietary code.*
  - `opencode/flint-v1.1-free` *(262K, `opencode-shared`)* — tool-heavy compile/test iteration loops.
  - `opencode/nemotron-3.5-lightning-free` *(262K, `opencode-shared`)* — fast search, boilerplate, quick `simplify`.
  - `codex` `gpt-6-luna` / `gpt-5.6-luna` *(verified 272K default / compacts ~258K, **`codex`**)* — separate heavy-duty fallback & correctness work when OpenCode is unavailable.
  - `antigravity_free` `gemini-4-hydrogen` & `gemini-helium` *(treated conservatively as ~250K scoped, **`antigravity_free`**)* — Hydrogen for general implementation & fixing review blockers; Helium for fast `verify`, `simplify`, `commit`, `pr`.
- **Narrow / 1–4 exact files ONLY → `--min-ctx 200k`:**
  - `opencode/deepseek-v4.1-flash-free` *(200K / 32K out, `opencode-shared`)* — surgical correctness-critical implementation (auth, SQL, concurrency) when given exact file paths. **Never use for PR reviews or broad repo exploration.**
  - `opencode/big-pickle` *(200K / 32K out, `opencode-shared`)* — focused single-module coding & tests.
  - `opencode/mimo-v2.6-flash-free` *(200K / 32K out, `opencode-shared`, vision)* — tiny fast chores, lint fixes, quick screenshot checks.

### Spillover & Pro Brain (Antigravity Main)
- **Light Pro spillover (only if all 3 free pools are dry):** `antigravity` `gemini-helium` first, then `gemini-4-hydrogen` (`thought_level: "medium"`).
- **Pro Brain:** `gemini-4-neon` (`medium`) for `rfc`, `linear-orchestration`, orchestration, and review triage; `gemini-4-neon` (`high`) for **single-pass** adversarial `pr-review` on risky diffs.

## 4. Approach A (Default): Low-Waste Brief-on-Disk Handoffs

1. Call `orchestrator_capabilities` once before the first `delegate_task` in a thread.
2. Pick a live model via `./scripts/model-pool.sh next --role <speed|correctness|vision|fast> --min-ctx <200k|250k|1m>`.
3. Write the brief **once** to `/tmp/handoffs/<slug>.md` using [resources/handoff-template.md](./resources/handoff-template.md).
4. Send a **2-line pointer** as the `delegate_task` `task` prompt (~25 tokens):
   ```text
   Read /tmp/handoffs/<slug>.md and implement it.
   Follow saif-rules, run verify before finishing, leave changes unstaged (never commit), write detailed notes to /tmp/handoffs/<slug>-notes.md, and reply in 3 lines max (status, files changed, verification result).
   ```
5. Use `isolation: "worktree"` for parallel code edits; `isolation: "shared"` for sequential edits or read-only research. Do not poll `task_status`.

### Rotating After a Rate Limit
1. Cancel the limited delegate with `task_cancel` (if still active).
2. Apply the right cooldown scope:
   - **Shared OpenCode gateway cap** (`Free usage limit reached` / `Free usage exceeded`): `./scripts/model-pool.sh limit-group opencode-shared 60` (leaves `iceman-free`, `codex`, and `antigravity_free` live!).
   - **Single-model throttle / 429** (or `iceman-free` / `codex` / `antigravity_free` limit): `./scripts/model-pool.sh limit <model-key> 45`.
3. **Never read the failed worker's partial diff into Neon's context:**
   - If `isolation: "shared"`, partial edits are already on disk.
   - If `isolation: "worktree"`, run `./scripts/save-worktree-patch.sh <worktree-dir> /tmp/handoffs/<slug>.patch` (do not read the patch).
4. Pick the next worker with `./scripts/model-pool.sh next --role <r> --min-ctx <c>` and dispatch a **2-line continuation pointer**:
   ```text
   Read /tmp/handoffs/<slug>.md and continue from existing git diff and /tmp/handoffs/<slug>-notes.md (apply /tmp/handoffs/<slug>.patch first if present).
   Follow saif-rules, run verify before finishing, leave changes unstaged (never commit), and reply in 3 lines max.
   ```

## 5. Approach B — Headless Auto-Fallback Runner (EXPLICIT USER ONLY)

> **HARD RULE:** NEVER run [scripts/run-free-worker.sh](./scripts/run-free-worker.sh) proactively or on your own. Invoke it **ONLY** when the user explicitly asks to use the headless/CLI fallback runner.

When explicitly requested:
```bash
./scripts/run-free-worker.sh --brief /tmp/handoffs/<slug>.md --cwd <repo-path> --role <speed|correctness|vision|fast> --min-ctx <200k|250k|1m>
```

---
name: bench
description: >-
  Measure performance empirically before and after a change across Go, PHP,
  SQL/DB queries, React/JS, or CLI commands. Use when optimizing code,
  investigating slowness, or verifying performance claims.
---

# Empirical Benchmarking

Measure first. Never guess or claim a change is faster without before/after numbers.

## Steps

1. **Define the exact workload** so before and after run the identical code path, input size, and environment.
2. **Capture the baseline BEFORE editing code:**
   - **Go:** `go test -run=^$ -bench=<Pattern> -benchmem -count=6 ./... | tee /tmp/bench-before.txt` (use `benchstat` if installed; add `-cpuprofile` / `-memprofile` when hunting bottlenecks).
   - **PHP / CLI / scripts / HTTP endpoints:** Run [scripts/bench-cmd.sh](./scripts/bench-cmd.sh) (uses `hyperfine` if available, otherwise a built-in nanosecond loop with min/median/mean/p95).
   - **SQL / Databases:** Capture `EXPLAIN (ANALYZE, BUFFERS)` (Postgres) or `EXPLAIN ANALYZE` (MySQL/SQLite query plan) plus query count (check for N+1s) and execution time on realistic row counts.
   - **React / JS / TS:** Use `vitest bench`, `bun` micro-benchmarks, bundle size (`build` output), or render timing via profiler/Playwright.
3. **Make one isolated optimization** at a time.
4. **Re-run the exact same benchmark** and compare against the baseline.
5. **Report results** using [resources/bench-report.md](./resources/bench-report.md).
6. **Honest verdict:** If the improvement is within noise or adds complexity for negligible gain, say so and recommend reverting it.

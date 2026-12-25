---
name: go-audit
description: >-
  Audit Go code and diffs for concurrency/goroutine leaks, context cancellation
  bugs, unclosed resources, error handling issues, races, and hot-path
  allocations. Use when reviewing, auditing, or hardening Go code.
---

# Go Systems Audit

Run deterministic Go checks first, then audit changed Go code for the real failure modes Go codebases hit in production.

## Steps

1. Run [scripts/go-check.sh](./scripts/go-check.sh) (pass a package path like `./internal/net/...` to scope to touched packages).
2. Read the changed/target Go files and audit specifically for:
   - **Goroutines & context:** goroutines spawned without a clear shutdown/exit path or `ctx.Done()` select; ignored `context.Context` on I/O, DB, or HTTP calls; uncancelled `context.WithCancel` / `WithTimeout` (`defer cancel()` missing).
   - **Resource leaks:** unclosed `resp.Body`, `sql.Rows` (plus missing `rows.Err()` check!), `sql.Stmt`, files, or `time.NewTicker` (`defer ticker.Stop()`); `defer` placed inside a loop.
   - **Concurrency & races:** shared map/slice writes without mutex/sync, copying `sync.Mutex` or `sync.WaitGroup` by value, lock held across network/blocking I/O, subtle `WaitGroup.Add` inside the goroutine instead of before `go`.
   - **Error handling:** silently swallowed errors (`_ = ...`), breaking `errors.Is`/`errors.As` by formatting with `%v` instead of `%w`, panics in library/request paths, `nil` interface traps.
   - **Hot-path performance:** avoidable slice/map reallocations (missing `make(..., 0, n)` in tight loops), string concatenation in loops, unbounded channel/buffer growth.
3. Skip formatting/style nits (`gofmt` owns those). Report concrete findings with `file:line`, failure mode, and smallest fix — or state cleanly if none were found.

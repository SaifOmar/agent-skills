---
name: laravel-audit
description: >-
  Audit PHP and Laravel code for N+1 Eloquent queries, missing authorization/
  policies, mass-assignment or SQL injection holes, blocking I/O in HTTP
  requests, and transaction pitfalls. Use when reviewing or hardening PHP or
  Laravel changes.
---

# PHP / Laravel Audit

Run available static analysis and test tools first, then audit changed PHP/Laravel files for real production bugs and security holes.

## Steps

1. Run [scripts/laravel-check.sh](./scripts/laravel-check.sh) (pass a test filter or path if targeting a single feature).
2. Audit the changed PHP/Laravel files specifically for:
   - **Authorization & tenant isolation:** missing Policy/Gate checks (`authorize()`, middleware, FormRequest `authorize()`), IDOR bugs where a route model binding isn't scoped to the authenticated user/tenant.
   - **Input & query safety:** mass-assignment holes (`$guarded = []` + `$request->all()` instead of `$request->validated()`), raw SQL (`DB::raw`, `whereRaw`, `orderByRaw`) interpolating user input without bindings.
   - **Eloquent & DB performance:** N+1 queries in loops/API resources (missing `with()` / `loadMissing()`), loading full tables with `->get()` instead of `chunk()`/`lazy()`/`cursor()`, unbounded queries missing pagination.
   - **Queues, I/O & transactions:** slow outbound HTTP/mail/webhook calls running synchronously inside web requests instead of queued jobs; holding `DB::transaction(...)` open during outbound HTTP calls (especially dangerous on SQLite!); dispatching queued jobs *inside* an uncommitted transaction without `afterCommit()`.
   - **Validation & edge cases:** missing FormRequest validation, silent null dereferences, timezone/date drift (`now()` vs UTC).
3. Skip formatting nits (`pint` owns those). Report concrete findings with `file:line`, impact, and minimal fix — or say clearly if the code is solid.

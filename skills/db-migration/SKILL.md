---
name: db-migration
description: >-
  Audit database migrations and SQL/ORM queries across Postgres, MySQL, and
  SQLite for table locks, missing indexes, rollback safety, data-loss risks,
  and N+1 patterns. Use when writing, reviewing, or debugging database
  migrations or schema changes.
---

# Database Migration & Query Audit

Catch lock hazards, irreversible data loss, and query traps before a migration hits production.

## Steps

1. Run [scripts/find-migrations.sh](./scripts/find-migrations.sh) to locate recent/changed migration files and detect the DB engine/ORM in this repo.
2. Read the changed migrations and affected queries/models and audit against these concrete checks:
   - **Lock & downtime hazards:**
     - **Postgres:** `CREATE INDEX` without `CONCURRENTLY` on existing large tables; `ALTER TABLE ... ADD COLUMN ... NOT NULL` without a safe default (or volatile default); changing column types in place; adding `FOREIGN KEY` / `CHECK` without `NOT VALID` + separate `VALIDATE CONSTRAINT`.
     - **MySQL:** `ALTER TABLE` forcing table copy on large tables; missing `ALGORITHM=INPLACE` awareness; charset/collation mismatches on FK columns.
     - **SQLite:** Holding transactions open across network/HTTP calls (write locks); `PRAGMA foreign_keys = ON` expectations; `ALTER TABLE` rebuilds dropping indexes/triggers.
   - **Data safety & backwards compatibility:**
     - Dropping or renaming columns/tables while old app code is still deployed (prefer expand → backfill → contract).
     - Destructive backfills without batching or idempotency.
     - Missing `UNIQUE`, `NOT NULL`, or foreign-key constraints that let invalid state sneak in.
   - **Query & index alignment:**
     - New `WHERE`, `JOIN`, `ORDER BY`, or foreign-key columns missing an appropriate index (check composite index column order!).
     - N+1 query loops introduced alongside the schema change.
   - **Rollback safety:** Verify the `down()` / rollback migration actually reverses `up()` cleanly (or explicitly document why it is irreversible).
3. **Dynamic check (when a local/test DB is available):** run the migration `up`, rollback `down`, and `up` again, plus relevant DB tests (`EXPLAIN ANALYZE` / `EXPLAIN QUERY PLAN` for new queries).
4. Report findings ranked by severity (`Blocker` / `Risk` / `Index note`) with exact `file:line`. If the migration is safe and clean, say so directly.

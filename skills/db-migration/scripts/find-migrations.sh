#!/usr/bin/env bash
set -euo pipefail

root="${1:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
echo "=== DB & Migration Scan: $root ==="

echo ""
echo "=== Changed Migration / Schema Files (git) ==="
if git -C "$root" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  changed=$(git -C "$root" status --short | awk '{print $2}' | grep -Ei 'migration|schema|\.sql$' || true)
  if [[ -n "$changed" ]]; then
    echo "$changed"
  else
    echo "none in working tree"
  fi
else
  echo "not a git repo"
fi

echo ""
echo "=== Migration / Schema Directories & Recent Files ==="
find "$root" -maxdepth 4 -type f \
  \( -path '*migration*' -o -name '*.sql' -o -name 'schema.prisma' -o -name 'schema.sql' \) \
  -not -path '*/node_modules/*' -not -path '*/vendor/*' -not -path '*/.git/*' 2>/dev/null \
  | sort | tail -n 15 | sed "s|$root/|- |" || true

echo ""
echo "=== Detected DB / Migration Hints ==="
[[ -f "$root/artisan" ]] && echo "- Laravel migrations (php artisan migrate:status / migrate:rollback --pretend)"
[[ -f "$root/prisma/schema.prisma" ]] && echo "- Prisma schema detected"
grep -RilE 'drizzle|goose|golang-migrate|sqlc|gorm|sqlite3|pgx|postgres|mysql' \
  "$root/go.mod" "$root/package.json" "$root/composer.json" 2>/dev/null | sed "s|$root/|- hint in |" || true

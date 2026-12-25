#!/usr/bin/env bash
set -euo pipefail

root="${1:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
[[ -d "$root" ]] || { echo "error: directory not found: $root" >&2; exit 1; }

echo "=== Repo Root: $root ==="

echo ""
echo "=== Top-Level Layout ==="
ls -1A "$root" | grep -vE '^(\.git|node_modules|vendor|target|dist|build|\.next)$' | head -n 40

echo ""
echo "=== Manifests & Docs ==="
for f in AGENTS.md GEMINI.md CLAUDE.md README.md go.mod composer.json package.json Cargo.toml pyproject.toml Makefile justfile docker-compose.yml compose.yml; do
  [[ -f "$root/$f" ]] && echo "- $f"
done

echo ""
echo "=== Likely Entrypoints & Routing ==="
find "$root" -maxdepth 4 -type f \
  \( -name 'main.go' -o -name 'artisan' -o -name 'web.php' -o -name 'api.php' -o -name 'App.tsx' -o -name 'main.tsx' -o -name 'index.ts' -o -name 'main.rs' -o -name 'main.c' \) \
  -not -path '*/node_modules/*' -not -path '*/vendor/*' -not -path '*/target/*' -not -path '*/.git/*' 2>/dev/null | head -n 20 | sed "s|$root/|- |" || true

echo ""
echo "=== Database / Migrations / Schema ==="
find "$root" -maxdepth 4 \
  \( -name '*migration*' -o -name '*schema*' -o -name '*.sql' -o -name 'prisma' \) \
  -not -path '*/node_modules/*' -not -path '*/vendor/*' -not -path '*/.git/*' 2>/dev/null | head -n 20 | sed "s|$root/|- |" || true

echo ""
echo "=== CI Workflows ==="
if [[ -d "$root/.github/workflows" ]]; then
  find "$root/.github/workflows" -maxdepth 1 -type f \( -name '*.yml' -o -name '*.yaml' \) 2>/dev/null | sort | sed "s|$root/|- |" || true
else
  echo "none"
fi

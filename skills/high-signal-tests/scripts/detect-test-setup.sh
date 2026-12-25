#!/usr/bin/env bash
set -euo pipefail

root="${1:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
echo "=== Test Setup in $root ==="

# Go
if [[ -f "$root/go.mod" ]]; then
  echo ""
  echo "=== Go ==="
  find "$root" -maxdepth 4 -name '*_test.go' -not -path '*/vendor/*' 2>/dev/null | head -n 10 | sed "s|$root/|- |" || true
fi

# PHP
if [[ -f "$root/composer.json" ]]; then
  echo ""
  echo "=== PHP ==="
  [[ -f "$root/tests/Pest.php" ]] && echo "Framework: Pest (tests/Pest.php found)"
  for cfg in phpunit.xml phpunit.xml.dist; do
    [[ -f "$root/$cfg" ]] && echo "Config: $cfg"
  done
  find "$root/tests" -maxdepth 4 -name '*Test.php' 2>/dev/null | head -n 10 | sed "s|$root/|- |" || true
fi

# JS / TS / React
if [[ -f "$root/package.json" ]]; then
  echo ""
  echo "=== JS / TS / React ==="
  for cfg in vitest.config.ts vitest.config.js jest.config.ts jest.config.js playwright.config.ts playwright.config.js; do
    [[ -f "$root/$cfg" ]] && echo "Config: $cfg"
  done
  find "$root" -maxdepth 5 \( -name '*.test.ts' -o -name '*.test.tsx' -o -name '*.spec.ts' -o -name '*.spec.tsx' \) \
    -not -path '*/node_modules/*' -not -path '*/dist/*' 2>/dev/null | head -n 10 | sed "s|$root/|- |" || true
fi

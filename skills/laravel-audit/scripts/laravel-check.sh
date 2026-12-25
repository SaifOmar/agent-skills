#!/usr/bin/env bash
set -euo pipefail

root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$root"

filter="${1:-}"
ran=0

if [[ -x "./vendor/bin/phpstan" ]]; then
  ran=1
  echo "=== PHPStan ==="
  ./vendor/bin/phpstan analyse --no-progress
elif [[ -x "./vendor/bin/psalm" ]]; then
  ran=1
  echo "=== Psalm ==="
  ./vendor/bin/psalm --no-progress
fi

if [[ -x "./vendor/bin/pint" ]]; then
  ran=1
  echo ""
  echo "=== Pint (--test) ==="
  ./vendor/bin/pint --test
fi

if [[ -x "./vendor/bin/pest" ]]; then
  ran=1
  echo ""
  echo "=== Pest ==="
  if [[ -n "$filter" ]]; then
    ./vendor/bin/pest --filter="$filter"
  else
    ./vendor/bin/pest
  fi
elif [[ -x "./vendor/bin/phpunit" ]]; then
  ran=1
  echo ""
  echo "=== PHPUnit ==="
  if [[ -n "$filter" ]]; then
    ./vendor/bin/phpunit --filter "$filter"
  else
    ./vendor/bin/phpunit
  fi
elif [[ -f "./artisan" ]]; then
  ran=1
  echo ""
  echo "=== php artisan test ==="
  if [[ -n "$filter" ]]; then
    php artisan test --filter="$filter"
  else
    php artisan test
  fi
fi

if [[ "$ran" -eq 0 ]]; then
  echo "No local PHPStan/Psalm/Pint/Pest/PHPUnit/Artisan binaries found in $root."
  if command -v php >/dev/null 2>&1; then
    echo "Running php -l syntax check on changed PHP files..."
    git diff --name-only HEAD -- '*.php' 2>/dev/null | while read -r f; do
      [[ -f "$f" ]] && php -l "$f"
    done
  fi
fi

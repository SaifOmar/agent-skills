#!/usr/bin/env bash
set -euo pipefail

root="${1:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
if [[ ! -d "$root" ]]; then
  echo "error: directory not found: $root" >&2
  exit 1
fi

echo "=== Target: $root ==="
found=0

# Go
if [[ -f "$root/go.mod" ]]; then
  found=1
  echo ""
  echo "=== Go ==="
  echo "- go test ./..."
  echo "- go test -race ./..."
  echo "- go vet ./..."
  if command -v golangci-lint >/dev/null 2>&1; then
    echo "- golangci-lint run"
  elif [[ -f "$root/.golangci.yml" || -f "$root/.golangci.yaml" ]]; then
    echo "- (config found for golangci-lint, binary not in PATH)"
  fi
fi

# PHP / Composer / Laravel
if [[ -f "$root/composer.json" ]]; then
  found=1
  echo ""
  echo "=== PHP ==="
  [[ -f "$root/artisan" ]] && echo "- php artisan test"
  [[ -x "$root/vendor/bin/pest" ]] && echo "- ./vendor/bin/pest"
  [[ -x "$root/vendor/bin/phpunit" ]] && echo "- ./vendor/bin/phpunit"
  [[ -x "$root/vendor/bin/phpstan" ]] && echo "- ./vendor/bin/phpstan analyse"
  [[ -x "$root/vendor/bin/psalm" ]] && echo "- ./vendor/bin/psalm"
  [[ -x "$root/vendor/bin/pint" ]] && echo "- ./vendor/bin/pint --test"
  if command -v jq >/dev/null 2>&1; then
    scripts=$(jq -r '.scripts // {} | keys[]' "$root/composer.json" 2>/dev/null || true)
    if [[ -n "$scripts" ]]; then
      echo "Composer scripts:"
      echo "$scripts" | sed 's/^/  composer /'
    fi
  fi
fi

# JS / TS / React / Node / Bun
if [[ -f "$root/package.json" ]]; then
  found=1
  pm="npm run"
  if [[ -f "$root/bun.lock" || -f "$root/bun.lockb" ]]; then
    pm="bun run"
  elif [[ -f "$root/pnpm-lock.yaml" ]]; then
    pm="pnpm"
  elif [[ -f "$root/yarn.lock" ]]; then
    pm="yarn"
  fi
  echo ""
  echo "=== JS / TS ($pm) ==="
  if command -v jq >/dev/null 2>&1; then
    jq -r --arg pm "$pm" '
      .scripts // {} | to_entries[]
      | select(.key | test("test|lint|type|check|build|fmt|format|e2e|tsc|vitest|jest|playwright"; "i"))
      | "- \($pm) \(.key)   # \(.value)"
    ' "$root/package.json" 2>/dev/null || true
  fi
  [[ -f "$root/tsconfig.json" ]] && echo "- (tsconfig.json present -> tsc --noEmit)"
fi

# Makefile / Justfile
if [[ -f "$root/Makefile" ]]; then
  targets=$(grep -E '^[a-zA-Z0-9_.-]+:' "$root/Makefile" | cut -d: -f1 | grep -Ei 'test|lint|check|vet|build|fmt|verify' || true)
  if [[ -n "$targets" ]]; then
    found=1
    echo ""
    echo "=== Makefile targets ==="
    echo "$targets" | sed 's/^/- make /'
  fi
fi

if [[ -f "$root/justfile" || -f "$root/Justfile" ]]; then
  found=1
  echo ""
  echo "=== Justfile present ==="
  echo "- run 'just --list' to inspect recipes"
fi

# GitHub Actions workflows
if [[ -d "$root/.github/workflows" ]]; then
  workflows=$(find "$root/.github/workflows" -maxdepth 1 -type f \( -name '*.yml' -o -name '*.yaml' \) 2>/dev/null | sort || true)
  if [[ -n "$workflows" ]]; then
    echo ""
    echo "=== CI Workflows ==="
    echo "$workflows" | sed "s|$root/|- |"
  fi
fi

if [[ "$found" -eq 0 ]]; then
  echo ""
  echo "No standard Go/PHP/JS/Make check manifests found at $root."
fi

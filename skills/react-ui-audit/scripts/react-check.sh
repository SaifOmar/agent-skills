#!/usr/bin/env bash
set -euo pipefail

root="${1:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
cd "$root"

if [[ ! -f "package.json" ]]; then
  echo "error: package.json not found in $root" >&2
  exit 1
fi

pm="npm run"
if [[ -f "bun.lock" || -f "bun.lockb" ]]; then
  pm="bun run"
elif [[ -f "pnpm-lock.yaml" ]]; then
  pm="pnpm"
elif [[ -f "yarn.lock" ]]; then
  pm="yarn"
fi

has_script() {
  jq -e --arg s "$1" '.scripts[$s] != null' package.json >/dev/null 2>&1
}

ran=0
for s in typecheck check-types tsc; do
  if has_script "$s"; then
    ran=1
    echo "=== $pm $s ==="
    $pm "$s"
    break
  fi
done

if [[ "$ran" -eq 0 && -f "tsconfig.json" && -x "./node_modules/.bin/tsc" ]]; then
  ran=1
  echo "=== tsc --noEmit ==="
  ./node_modules/.bin/tsc --noEmit
fi

for s in lint check; do
  if has_script "$s"; then
    ran=1
    echo ""
    echo "=== $pm $s ==="
    $pm "$s"
    break
  fi
done

if has_script "test"; then
  ran=1
  echo ""
  echo "=== $pm test (check script output — run targeted test if watch mode) ==="
  jq -r '.scripts.test' package.json
fi

if [[ "$ran" -eq 0 ]]; then
  echo "No typecheck/lint/test scripts detected in $root/package.json."
fi

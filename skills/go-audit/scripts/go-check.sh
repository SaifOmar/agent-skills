#!/usr/bin/env bash
set -euo pipefail

pkg="${1:-./...}"

if ! command -v go >/dev/null 2>&1; then
  echo "error: go not found in PATH" >&2
  exit 1
fi
if [[ ! -f "go.mod" ]]; then
  root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
  if [[ -f "$root/go.mod" ]]; then
    cd "$root"
  else
    echo "error: go.mod not found" >&2
    exit 1
  fi
fi

echo "=== go vet $pkg ==="
go vet "$pkg"

echo ""
echo "=== go test -race -count=1 $pkg ==="
go test -race -count=1 "$pkg"

if command -v golangci-lint >/dev/null 2>&1; then
  echo ""
  echo "=== golangci-lint run ==="
  golangci-lint run
elif command -v staticcheck >/dev/null 2>&1; then
  echo ""
  echo "=== staticcheck $pkg ==="
  staticcheck "$pkg"
fi

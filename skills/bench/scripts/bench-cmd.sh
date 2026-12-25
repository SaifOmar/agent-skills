#!/usr/bin/env bash
set -euo pipefail

runs=10
warmup=2

usage() {
  echo "Usage: $0 [-n runs] [-w warmup] -- <command...>" >&2
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -n) runs="${2:-}"; shift 2 ;;
    -w) warmup="${2:-}"; shift 2 ;;
    --) shift; break ;;
    -h|--help) usage ;;
    *) break ;;
  esac
done

[[ $# -gt 0 ]] || usage

if command -v hyperfine >/dev/null 2>&1; then
  cmd_str=$(printf '%q ' "$@")
  exec hyperfine --warmup "$warmup" --runs "$runs" "$cmd_str"
fi

echo "Command: $*"
echo "Warmup: $warmup | Runs: $runs (built-in timer; install hyperfine for richer stats)"

for ((i = 1; i <= warmup; i++)); do
  "$@" >/dev/null 2>&1
done

times_ms=()
for ((i = 1; i <= runs; i++)); do
  start_ns=$(date +%s%N)
  "$@" >/dev/null 2>&1
  end_ns=$(date +%s%N)
  elapsed_ms=$(awk -v s="$start_ns" -v e="$end_ns" 'BEGIN { printf "%.3f", (e - s) / 1000000 }')
  times_ms+=("$elapsed_ms")
done

printf '%s\n' "${times_ms[@]}" | sort -n | awk '
  {
    a[NR] = $1
    sum += $1
  }
  END {
    n = NR
    mean = sum / n
    if (n % 2 == 1) {
      med = a[(n + 1) / 2]
    } else {
      med = (a[n / 2] + a[n / 2 + 1]) / 2
    }
    p95_idx = int((n * 95 + 99) / 100)
    if (p95_idx < 1) p95_idx = 1
    if (p95_idx > n) p95_idx = n
    printf "min:    %.3f ms\n", a[1]
    printf "median: %.3f ms\n", med
    printf "mean:   %.3f ms\n", mean
    printf "p95:    %.3f ms\n", a[p95_idx]
    printf "max:    %.3f ms\n", a[n]
  }
'

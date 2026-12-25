#!/usr/bin/env bash
set -euo pipefail

# EXPLICIT USER INVOCATION ONLY.
# Headless auto-fallback runner across free CLI models (OpenCode + Codex)
# so rate-limit retries consume 0 orchestrator (Neon) tokens.

script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
pool_script="$script_dir/model-pool.sh"

brief=""
cwd="$(pwd)"
role="speed"
min_ctx="200k"
cooldown_mins=45
group_cooldown_mins=60
dry_run=0
patch_file=""

usage() {
  cat >&2 <<'EOF'
Usage: run-free-worker.sh --brief <file> [--cwd <dir>] [--role speed|correctness|vision|fast] [--min-ctx 200k|250k|1m] [--patch <file>] [--cooldown-mins 45] [--dry-run]
EOF
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --brief) brief="${2:-}"; shift 2 ;;
    --cwd) cwd="${2:-}"; shift 2 ;;
    --role|--mode) role="${2:-speed}"; shift 2 ;;
    --min-ctx) min_ctx="${2:-200k}"; shift 2 ;;
    --patch) patch_file="${2:-}"; shift 2 ;;
    --cooldown-mins) cooldown_mins="${2:-45}"; shift 2 ;;
    --dry-run) dry_run=1; shift ;;
    -h|--help) usage ;;
    *) usage ;;
  esac
done

[[ -n "$brief" && -f "$brief" ]] || { echo "error: --brief file not found: $brief" >&2; exit 1; }
[[ -d "$cwd" ]] || { echo "error: --cwd directory not found: $cwd" >&2; exit 1; }

brief_abs=$(realpath "$brief")
cwd_abs=$(realpath "$cwd")
slug=$(basename "$brief_abs" .md)
notes_file="$(dirname "$brief_abs")/${slug}-notes.md"
log_file="$(dirname "$brief_abs")/${slug}-run.log"

is_shared_opencode_cap() {
  local file="$1"
  grep -Eiq 'free usage (limit|exceeded)|subscribe to opencode|daily free (limit|usage)' "$file"
}

is_rate_limit_error() {
  local file="$1"
  grep -Eiq '(^|[^0-9])429([^0-9]|$)|rate[ _-]?limit|quota|too many requests|usage limit|resource_exhausted|capacity|overloaded|credit balance|limit exceeded' "$file"
}

build_prompt() {
  local p="Read $brief_abs and complete it."
  if [[ -n "$patch_file" && -f "$patch_file" ]]; then
    p+=" First apply $patch_file if not already applied."
  fi
  p+=" Check git status/diff and $notes_file (if present) to continue any existing partial work."
  p+=" Follow saif-rules, run verify before finishing, leave all changes unstaged (never commit or push), write detailed notes to $notes_file, and end with a 3-line summary (status, files changed, verification result)."
  printf '%s' "$p"
}

prompt=$(build_prompt)
attempts=0

while true; do
  next_json=$("$pool_script" next --role "$role" --min-ctx "$min_ctx" --cli-only 2>/dev/null || true)
  if [[ -z "$next_json" ]]; then
    echo "FAILED: all CLI free models for role=$role min_ctx=$min_ctx are exhausted or on cooldown." >&2
    echo "Log: $log_file | Notes: $notes_file" >&2
    exit 2
  fi

  key=$(echo "$next_json" | jq -r '.key')
  model=$(echo "$next_json" | jq -r '.model')
  group=$(echo "$next_json" | jq -r '.quotaGroup')
  cli=$(echo "$next_json" | jq -r '.cli')
  variant=$(echo "$next_json" | jq -r '.options.variant // empty')
  effort=$(echo "$next_json" | jq -r '.options.reasoningEffort // "medium"')

  attempts=$((attempts + 1))

  if [[ "$cli" == "opencode" ]]; then
    if ! command -v opencode >/dev/null 2>&1; then
      "$pool_script" limit "$key" 5 >/dev/null
      continue
    fi
    oc_model="$model"
    [[ -n "$variant" ]] && oc_model="${model}#${variant}"
    cmd=(opencode run --auto --archived --model "$oc_model" "$prompt")
  elif [[ "$cli" == "codex" ]]; then
    if ! command -v codex >/dev/null 2>&1; then
      "$pool_script" limit "$key" 5 >/dev/null
      continue
    fi
    last_msg="$(dirname "$brief_abs")/${slug}-codex-last.md"
    cmd=(codex exec --ephemeral -s workspace-write -C "$cwd_abs" -m "$model" -c "model_reasoning_effort=\"$effort\"" -o "$last_msg" "$prompt")
  else
    "$pool_script" limit "$key" 5 >/dev/null
    continue
  fi

  if [[ "$dry_run" -eq 1 ]]; then
    echo "DRY RUN (attempt $attempts)"
    echo "Model: $key (group=$group, cli=$cli)"
    echo "CWD: $cwd_abs"
    echo "Notes: $notes_file"
    printf 'Command:'
    printf ' %q' "${cmd[@]}"
    echo ""
    exit 0
  fi

  echo "[attempt $attempts] running $key ($group) in $cwd_abs ..." >&2
  set +e
  if [[ "$cli" == "opencode" ]]; then
    (cd "$cwd_abs" && "${cmd[@]}") >"$log_file" 2>&1
  else
    "${cmd[@]}" >"$log_file" 2>&1
  fi
  rc=$?
  set -e

  if [[ "$rc" -eq 0 ]] && ! is_rate_limit_error "$log_file"; then
    echo "MODEL_USED: $key"
    echo "ATTEMPTS: $attempts"
    echo "NOTES_FILE: $notes_file"
    echo "LOG_FILE: $log_file"
    echo "--- Tail ---"
    if [[ "$cli" == "codex" && -s "${last_msg:-}" ]]; then
      tail -n 15 "$last_msg"
    else
      tail -n 15 "$log_file"
    fi
    exit 0
  fi

  if is_shared_opencode_cap "$log_file" && [[ "$group" == "opencode-shared" ]]; then
    "$pool_script" limit-group "opencode-shared" "$group_cooldown_mins" >&2
    echo "[attempt $attempts] OpenCode shared cap hit; cooling down opencode-shared and rotating to separate quota..." >&2
    continue
  fi

  if is_rate_limit_error "$log_file"; then
    "$pool_script" limit "$key" "$cooldown_mins" >&2
    echo "[attempt $attempts] rate limit detected on $key; rotating to next free model..." >&2
    continue
  fi

  echo "MODEL_FAILED: $key (exit $rc, non-rate-limit error)" >&2
  echo "LOG_FILE: $log_file" >&2
  tail -n 20 "$log_file" >&2
  exit "$rc"
done

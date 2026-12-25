#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
catalog_file="${T3_MODEL_CATALOG_FILE:-$script_dir/../resources/model-catalog.json}"
state_file="${T3_MODEL_COOLDOWNS_FILE:-/tmp/t3-model-cooldowns.json}"
live_cache="${T3_OPENCODE_LIVE_CACHE:-/tmp/t3-opencode-live.txt}"
live_ttl_secs=300

if ! command -v jq >/dev/null 2>&1; then
  echo "error: jq is required" >&2
  exit 1
fi
[[ -f "$catalog_file" ]] || { echo "error: catalog not found: $catalog_file" >&2; exit 1; }

init_state() {
  if [[ ! -f "$state_file" ]] || ! jq -e 'type == "object" and has("models") and has("groups")' "$state_file" >/dev/null 2>&1; then
    printf '{"models":{},"groups":{}}\n' > "$state_file"
  fi
}

prune_state() {
  init_state
  local now tmp
  now=$(date +%s)
  tmp=$(mktemp)
  jq --argjson now "$now" '
    {
      models: (.models | with_entries(select(.value > $now))),
      groups: (.groups | with_entries(select(.value > $now)))
    }
  ' "$state_file" > "$tmp"
  mv "$tmp" "$state_file"
}

refresh_opencode_live() {
  local force="${1:-0}"
  if ! command -v opencode >/dev/null 2>&1; then
    return 0
  fi
  if [[ "$force" -eq 0 && -f "$live_cache" ]]; then
    local now mtime
    now=$(date +%s)
    mtime=$(stat -c %Y "$live_cache" 2>/dev/null || echo 0)
    if (( now - mtime < live_ttl_secs )); then
      return 0
    fi
  fi
  local tmp
  tmp=$(mktemp)
  if opencode models 2>/dev/null | grep '^opencode/' | sort -u > "$tmp" && [[ -s "$tmp" ]]; then
    mv "$tmp" "$live_cache"
  else
    rm -f "$tmp"
  fi
}

live_json_array() {
  if [[ -f "$live_cache" && -s "$live_cache" ]]; then
    jq -R -s 'split("\n") | map(select(length > 0))' "$live_cache"
  else
    printf '[]'
  fi
}

parse_ctx_k() {
  local raw="${1,,}"
  case "$raw" in
    1m|1000k) echo 1000 ;;
    250k|256k|262k|med|medium) echo 250 ;;
    200k|small|any) echo 200 ;;
    *k) echo "${raw%k}" ;;
    *) echo "$raw" ;;
  esac
}

usage() {
  cat >&2 <<'EOF'
Usage:
  model-pool.sh status
  model-pool.sh sync
  model-pool.sh limit <model-key> [minutes=45]
  model-pool.sh limit-group <quota-group> [minutes=60]
  model-pool.sh clear [key-or-group]
  model-pool.sh add <opencode/slug> [--group opencode-separate|opencode-shared] [--ctx 262k|1m|200k] [--role speed|correctness|vision|fast] [--vision]
  model-pool.sh ignore <opencode/slug>
  model-pool.sh next [speed|correctness|vision|fast] [--role <r>] [--min-ctx 200k|250k|1m] [--cli-only]
  model-pool.sh list [speed|correctness|vision|fast] [--role <r>] [--min-ctx 200k|250k|1m] [--cli-only]
EOF
  exit 1
}

cmd="${1:-}"
[[ -n "$cmd" ]] || usage
shift

case "$cmd" in
  status)
    prune_state
    now=$(date +%s)
    m_count=$(jq '.models | length' "$state_file")
    g_count=$(jq '.groups | length' "$state_file")
    if [[ "$m_count" -eq 0 && "$g_count" -eq 0 ]]; then
      echo "No models or quota groups on cooldown."
      exit 0
    fi
    if [[ "$g_count" -gt 0 ]]; then
      echo "=== Group Cooldowns ==="
      jq -r --argjson now "$now" '.groups | to_entries[] | "group:\(.key)  (\((((.value - $now) + 59) / 60) | floor)m left)"' "$state_file"
    fi
    if [[ "$m_count" -gt 0 ]]; then
      echo "=== Model Cooldowns ==="
      jq -r --argjson now "$now" '.models | to_entries[] | "\(.key)  (\((((.value - $now) + 59) / 60) | floor)m left)"' "$state_file"
    fi
    ;;

  sync)
    refresh_opencode_live 1
    if [[ ! -f "$live_cache" || ! -s "$live_cache" ]]; then
      echo "warning: could not read live 'opencode models' list" >&2
      exit 1
    fi
    live_arr=$(live_json_array)
    new_models=$(jq -r --argjson live "$live_arr" '
      (.models | map(.key)) + (.ignored // []) as $known |
      $live | map(select(. as $m | ($known | index($m)) == null)) | .[]
    ' "$catalog_file")
    vanished=$(jq -r --argjson live "$live_arr" '
      .models | map(select(.providerInstanceId == "opencode")) | map(.key) |
      map(select(. as $m | ($live | index($m)) == null)) | .[]
    ' "$catalog_file")

    echo "Synced $(wc -l < "$live_cache") live OpenCode model(s)."
    if [[ -n "$vanished" ]]; then
      echo "VANISHED_MODELS (auto-skipped until they return):"
      echo "$vanished" | sed 's/^/  - /'
    else
      echo "VANISHED_MODELS: none"
    fi
    if [[ -n "$new_models" ]]; then
      echo "NEW_MODELS (ask user before adding):"
      echo "$new_models" | sed 's/^/  - /'
    else
      echo "NEW_MODELS: none"
    fi
    ;;

  limit)
    key="${1:-}"
    mins="${2:-45}"
    [[ -n "$key" ]] || usage
    prune_state
    until_ts=$(( $(date +%s) + mins * 60 ))
    tmp=$(mktemp)
    jq --arg k "$key" --argjson ts "$until_ts" '.models[$k] = $ts' "$state_file" > "$tmp"
    mv "$tmp" "$state_file"
    echo "Marked model limited: $key (${mins}m cooldown)"
    ;;

  limit-group)
    grp="${1:-}"
    mins="${2:-60}"
    [[ -n "$grp" ]] || usage
    prune_state
    until_ts=$(( $(date +%s) + mins * 60 ))
    tmp=$(mktemp)
    jq --arg g "$grp" --argjson ts "$until_ts" '.groups[$g] = $ts' "$state_file" > "$tmp"
    mv "$tmp" "$state_file"
    echo "Marked quota group limited: $grp (${mins}m cooldown)"
    ;;

  clear)
    init_state
    target="${1:-}"
    if [[ -z "$target" ]]; then
      printf '{"models":{},"groups":{}}\n' > "$state_file"
      echo "Cleared all model and group cooldowns."
    else
      tmp=$(mktemp)
      jq --arg k "$target" 'del(.models[$k]) | del(.groups[$k])' "$state_file" > "$tmp"
      mv "$tmp" "$state_file"
      echo "Cleared cooldown: $target"
    fi
    ;;

  add)
    slug="${1:-}"
    [[ -n "$slug" ]] || usage
    shift
    group="opencode-separate"
    ctx_k=262
    role="speed"
    vision=false
    while [[ $# -gt 0 ]]; do
      case "$1" in
        --group) group="${2:-}"; shift 2 ;;
        --ctx) ctx_k=$(parse_ctx_k "${2:-262k}"); shift 2 ;;
        --role) role="${2:-speed}"; shift 2 ;;
        --vision) vision=true; shift ;;
        *) usage ;;
      esac
    done

    p_speed=28; p_corr=32; p_vis=999; p_fast=28
    case "$role" in
      speed) p_speed=15 ;;
      correctness) p_corr=15 ;;
      vision) vision=true; p_vis=15 ;;
      fast) p_fast=12 ;;
    esac
    if [[ "$vision" == "true" && "$p_vis" -eq 999 ]]; then
      p_vis=35
    fi

    tmp=$(mktemp)
    jq \
      --arg key "$slug" \
      --arg group "$group" \
      --argjson ctxK "$ctx_k" \
      --argjson vision "$vision" \
      --argjson ps "$p_speed" \
      --argjson pc "$p_corr" \
      --argjson pv "$p_vis" \
      --argjson pf "$p_fast" '
      .ignored = ((.ignored // []) | map(select(. != $key))) |
      .models = (
        (.models | map(select(.key != $key))) + [{
          key: $key,
          providerInstanceId: "opencode",
          model: $key,
          quotaGroup: $group,
          ctxK: $ctxK,
          vision: $vision,
          cli: "opencode",
          options: {},
          priority: { speed: $ps, correctness: $pc, vision: $pv, fast: $pf }
        }]
      )
    ' "$catalog_file" > "$tmp"
    mv "$tmp" "$catalog_file"
    echo "Added $slug (group=$group, ctx=${ctx_k}k, role=$role, vision=$vision)"
    ;;

  ignore)
    slug="${1:-}"
    [[ -n "$slug" ]] || usage
    tmp=$(mktemp)
    jq --arg k "$slug" '
      .ignored = (((.ignored // []) + [$k]) | unique)
    ' "$catalog_file" > "$tmp"
    mv "$tmp" "$catalog_file"
    echo "Ignored $slug (will not prompt on sync)"
    ;;

  next|list)
    prune_state
    refresh_opencode_live 0
    role="speed"
    min_ctx_k=200
    cli_only=0
    while [[ $# -gt 0 ]]; do
      case "$1" in
        speed|correctness|vision|fast) role="$1"; shift ;;
        --role) role="${2:-speed}"; shift 2 ;;
        --min-ctx) min_ctx_k=$(parse_ctx_k "${2:-200k}"); shift 2 ;;
        --cli-only) cli_only=1; shift ;;
        *) usage ;;
      esac
    done

    now=$(date +%s)
    live_arr=$(live_json_array)
    candidates=$(jq -c \
      --slurpfile st "$state_file" \
      --argjson now "$now" \
      --argjson live "$live_arr" \
      --arg role "$role" \
      --argjson minCtx "$min_ctx_k" \
      --argjson cliOnly "$cli_only" '
      ($st[0].models // {}) as $mc |
      ($st[0].groups // {}) as $gc |
      .models
      | map(select(.ctxK >= $minCtx))
      | map(select($cliOnly == 0 or .cli != "t3-only"))
      | map(select($role != "vision" or .vision == true))
      | map(select(($mc[.key] // 0) <= $now))
      | map(select(($gc[.quotaGroup] // 0) <= $now))
      | map(select(
          .key as $k |
          .providerInstanceId != "opencode"
          or ($live | length) == 0
          or ($live | index($k)) != null
        ))
      | sort_by(.priority[$role] // 999)
    ' "$catalog_file")

    count=$(echo "$candidates" | jq 'length')
    if [[ "$count" -eq 0 ]]; then
      echo "error: no available free models for role=$role min_ctx=${min_ctx_k}k (check 'model-pool.sh status' or split task into smaller slices)" >&2
      exit 2
    fi

    if [[ "$cmd" == "next" ]]; then
      echo "$candidates" | jq -c '.[0] | {key, providerInstanceId, model, quotaGroup, ctxK, options, cli}'
    else
      echo "$candidates" | jq -r '.[] | "\(.key)\t\(.quotaGroup)\t\(.ctxK)k\t\(.cli)"'
    fi
    ;;

  *)
    usage
    ;;
esac

#!/usr/bin/env bash
set -euo pipefail

remote="${PULL_DOC_REMOTE:-gdrive}"
folder=""
out_dir=""
mode="search"
query=""
list_limit=10

usage() {
  cat >&2 <<'EOF'
Usage:
  pull-doc.sh --list [N] [--folder <drive-dir>]
  pull-doc.sh --latest [--folder <drive-dir>] [--out <local-dir>]
  pull-doc.sh "<title-or-id>" [--folder <drive-dir>] [--out <local-dir>]
EOF
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --list)
      mode="list"
      shift
      if [[ $# -gt 0 && "$1" =~ ^[0-9]+$ ]]; then
        list_limit="$1"
        shift
      fi
      ;;
    --latest) mode="latest"; shift ;;
    --folder) folder="${2:-}"; shift 2 ;;
    --out) out_dir="${2:-}"; shift 2 ;;
    -h|--help) usage ;;
    *)
      if [[ -z "$query" ]]; then
        query="$1"
        shift
      else
        usage
      fi
      ;;
  esac
done

for cmd in rclone jq python3; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "error: $cmd not found" >&2; exit 1; }
done

target="${remote}:${folder}"

fetch_docs_json() {
  rclone lsjson "$target" --drive-export-formats md --files-only --max-depth 1 2>/dev/null \
    | jq 'map(select(.Size == -1 and (.Name | endswith(".md")))) | sort_by(.ModTime) | reverse'
}

docs_json=$(fetch_docs_json)
doc_count=$(echo "$docs_json" | jq 'length')

if [[ "$doc_count" -eq 0 ]]; then
  echo "No Google Docs found in $target" >&2
  exit 1
fi

if [[ "$mode" == "list" ]]; then
  echo "Recent Google Docs in $target:"
  echo "$docs_json" | jq -r --argjson n "$list_limit" '
    .[:$n] | to_entries[] |
    "[\(.key + 1)] \(.value.ModTime[:16] | gsub("T"; " "))  \(.value.Name | sub("\\.md$"; ""))  (id: \(.value.ID))"
  '
  exit 0
fi

if [[ "$mode" == "latest" ]]; then
  chosen=$(echo "$docs_json" | jq -c '.[0]')
else
  [[ -n "$query" ]] || usage
  chosen=$(echo "$docs_json" | jq -c --arg q "${query,,}" '
    map(select((.Name | ascii_downcase | contains($q)) or (.ID == $q))) | .[0] // empty
  ')
  if [[ -z "$chosen" ]]; then
    echo "error: no Google Doc matching '$query' in $target" >&2
    echo "Recent docs:" >&2
    echo "$docs_json" | jq -r '.[:5][] | "  - \(.Name | sub("\\.md$"; ""))"' >&2
    exit 1
  fi
fi

doc_name=$(echo "$chosen" | jq -r '.Name')
doc_title="${doc_name%.md}"
doc_id=$(echo "$chosen" | jq -r '.ID')
doc_mod=$(echo "$chosen" | jq -r '.ModTime')

# Self-aware destination: <repo>/docs/specs if inside a git repo, else ~/Documents/agent-docs
if [[ -z "$out_dir" ]]; then
  repo_root=$(git rev-parse --show-toplevel 2>/dev/null || true)
  if [[ -n "$repo_root" ]]; then
    out_dir="$repo_root/docs/specs"
  else
    out_dir="$HOME/Documents/agent-docs"
  fi
fi

slug=$(printf '%s' "$doc_title" \
  | tr '[:upper:]' '[:lower:]' \
  | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//' \
  | cut -c1-64)
[[ -n "$slug" ]] || slug="doc-${doc_id:0:8}"

mkdir -p "$out_dir"
out_md="$out_dir/${slug}.md"
assets_dir="$out_dir/assets/${slug}"
tmp_raw=$(mktemp)
trap 'rm -f "$tmp_raw"' EXIT

remote_file="${remote}:${folder:+${folder}/}${doc_name}"
rclone cat "$remote_file" --drive-export-formats md > "$tmp_raw" 2>/dev/null

pulled_at=$(date -Iseconds)

# Extract inline base64 images (so they don't bloat context) and prepend self-aware frontmatter.
img_count=$(python3 - "$tmp_raw" "$out_md" "$assets_dir" "$slug" "$doc_title" "$doc_id" "$doc_mod" "$pulled_at" <<'PY'
import base64, os, re, sys

raw_path, out_md, assets_dir, slug, title, doc_id, mod_time, pulled_at = sys.argv[1:9]
text = open(raw_path, "r", encoding="utf-8", errors="replace").read()

ext_map = {"png": "png", "jpeg": "jpg", "jpg": "jpg", "gif": "gif", "webp": "webp", "svg+xml": "svg"}
img_num = 0
ref_map = {}

def save_b64(mime, b64_data):
    global img_num
    img_num += 1
    ext = ext_map.get(mime.lower(), "png")
    os.makedirs(assets_dir, exist_ok=True)
    fname = f"img-{img_num}.{ext}"
    fpath = os.path.join(assets_dir, fname)
    with open(fpath, "wb") as f:
        f.write(base64.b64decode(re.sub(r"\s+", "", b64_data)))
    return f"./assets/{slug}/{fname}"

# 1. Markdown reference definitions: [image1]: <data:image/png;base64,...>
def repl_ref(m):
    label, mime, b64 = m.group(1), m.group(2), m.group(3)
    rel = save_b64(mime, b64)
    ref_map[label] = rel
    return f"[{label}]: {rel}"

text = re.sub(
    r'^\[([^\]]+)\]:\s*<?data:image/([a-zA-Z0-9+.-]+);base64,([A-Za-z0-9+/=\s]+)>?\s*$',
    repl_ref,
    text,
    flags=re.MULTILINE,
)

# 2. Inline markdown images: ![alt](data:image/png;base64,...)
def repl_inline(m):
    alt, mime, b64 = m.group(1), m.group(2), m.group(3)
    rel = save_b64(mime, b64)
    return f"![{alt}]({rel})"

text = re.sub(
    r'!\[([^\]]*)\]\(data:image/([a-zA-Z0-9+.-]+);base64,([A-Za-z0-9+/=\s]+)\)',
    repl_inline,
    text,
)

safe_title = title.replace('"', '\\"')
header = (
    "---\n"
    f'source: google-docs\n'
    f'title: "{safe_title}"\n'
    f'doc_id: "{doc_id}"\n'
    f'doc_modified: "{mod_time}"\n'
    f'pulled_at: "{pulled_at}"\n'
    "---\n\n"
)

with open(out_md, "w", encoding="utf-8") as f:
    f.write(header + text.lstrip())

print(img_num)
PY
)

echo "Saved: $out_md"
echo "Title: $doc_title (id: $doc_id)"
if [[ "$img_count" -gt 0 ]]; then
  echo "Extracted $img_count image(s) -> $assets_dir"
else
  echo "Images: none"
fi

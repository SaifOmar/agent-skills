#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <skill-name> \"<description>\"" >&2
  exit 1
fi

name="$1"
desc="$2"

if [[ ! "$name" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
  echo "error: skill name must be lowercase alphanumeric + hyphens (got: $name)" >&2
  exit 1
fi

skill_dir="$HOME/.agents/skills/$name"
if [[ -e "$skill_dir" ]]; then
  echo "error: skill already exists: $skill_dir" >&2
  exit 1
fi

mkdir -p "$skill_dir/scripts" "$skill_dir/resources"

cat > "$skill_dir/SKILL.md" <<EOF
---
name: $name
description: >-
  $desc
---

# ${name}

## Steps

1. Describe the first deterministic step or script call.
2. Describe decision rules and guardrails.
3. Describe verification before finishing.
EOF

mkdir -p "$HOME/.gemini/config/skills" "$HOME/.claude/skills"
ln -sfn "$skill_dir" "$HOME/.gemini/config/skills/$name"
ln -sfn "$skill_dir" "$HOME/.claude/skills/$name"

echo "Scaffolded: $skill_dir"
echo "Symlinked:  $HOME/.gemini/config/skills/$name"
echo "Symlinked:  $HOME/.claude/skills/$name"

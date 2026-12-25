---
name: skill-maker
description: >-
  Scaffold, create, or audit global agent skills consistently in
  ~/.agents/skills/ with symlinks to Gemini and Claude, concise SKILL.md,
  deterministic scripts, and smoke tests. Use when creating a new skill or
  tightening an existing one.
---

# Skill Maker

Build lean, deterministic, cross-harness skills without prompt bloat.

## Design Rules

1. **Canonical home:** Create every global skill in `~/.agents/skills/<name>/` and symlink it into `~/.gemini/config/skills/<name>` and `~/.claude/skills/<name>` (covers Antigravity, OpenCode, Codex, and Claude Code).
2. **Concise `SKILL.md` (<100–120 lines):**
   - YAML frontmatter with hyphenated lowercase `name` and a crisp third-person `description` stating **what** it does and **when** to trigger.
   - Only unique procedures, decision rules, and guardrails — never teach the agent generic coding basics it already knows.
3. **Offload plumbing to `scripts/`:**
   - Put deterministic git, `gh`, scan, or check sequences into `scripts/*.sh` (`#!/usr/bin/env bash`, `set -euo pipefail`, `chmod +x`).
4. **Offload output shape to `resources/`:**
   - Put Markdown templates, checklists, or JSON catalogs in `resources/` so `SKILL.md` stays short (progressive disclosure).

## Steps

1. Run [scripts/scaffold-skill.sh](./scripts/scaffold-skill.sh) `<skill-name> "<one-line description>"` to create the directory, starter `SKILL.md`, and symlinks.
2. Fill in `SKILL.md`, any `scripts/*.sh`, and any `resources/*` templates.
3. **Verify before finishing:**
   - Run `bash -n` on every script in `scripts/`.
   - Smoke-test every script (in a temp dir if it touches git/files) and validate any JSON with `jq empty`.
   - Confirm symlinks in `~/.gemini/config/skills/` and `~/.claude/skills/` resolve cleanly.

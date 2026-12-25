---
name: saif-rules
description: Enforces minimal, straightforward code changes. Use when modifying existing code or implementing new features to ensure simplicity, prevent overengineering, and avoid breaking existing functionality.
---

# Saif Rules

## Core Rules

- Keep changes as simple and straightforward as possible
- No comments added unless explicitly requested
- Don't overengineer what can be done easily
- Always consider the codebase as a whole before making changes
- Ensure required features don't break anything else
- Never do anything proactively — only act on explicit user requests

## Approach

1. Make the smallest change that solves the problem
2. Use existing patterns and utilities in the codebase
3. Verify no existing functionality is affected
4. Stop after completing the requested task
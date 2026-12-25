---
name: commit
description: >-
  Break work into clean, reviewable incremental commits with plain
  human-friendly messages. Use when asked to commit changes, split work into
  incremental commits, or write commit messages.
---

# Incremental Commits

Break work into logical, reviewable commits stacked cleanly on top of each other, using plain human-friendly messages.

## Steps

1. Run [scripts/commit-context.sh](./scripts/commit-context.sh) to inspect working tree status, diffstats, and recent repo commits.
2. Plan the commit stack before staging anything:
   - Break work into incremental commits on top of each other.
   - Avoid tiny micro-commits and avoid one mega commit.
   - Prioritize each commit shipping a coherent, reviewable unit of work that leaves the codebase in a valid state.
   - If the entire diff is already one small cohesive change, make a single commit.
3. Write commit messages following [resources/commit-style.md](./resources/commit-style.md):
   - Plain imperative sentences (Mitchell style): no jargon, no semicolons, no em-dashes.
   - Simple explanation of **what** was done and **why**.
   - Include benchmarks only if relevant **and already run** during the work. Never pause to run new benchmarks just for a commit message.
   - Include issue/PR references when relevant (e.g. Linear issue ID).
   - **Never** add a `Co-Authored-By` trailer.
   - **Never** run `git push` unless the user explicitly asks to push.
   - Only use a prefix like `fix:` if the repository strictly enforces conventional commits via hooks/CI; keep the text itself plain and human-friendly.
4. Stage each slice cleanly and commit it. Do not leave accidental or unrelated files staged.
5. Finish by showing `git log --stat -n <count>` for the commits created.

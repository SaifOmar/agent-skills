---
name: react-ui-audit
description: >-
  Audit React and TypeScript frontend code for unnecessary useEffect hooks,
  missing loading/empty/error states, stale closures, re-render traps, broken
  keyboard/accessibility flows, and bundle bloat. Use when reviewing or
  polishing React UI changes.
---

# React / TypeScript UI Audit

Run real frontend checks first, then audit changed React components for state bugs, UX gaps, and accessibility/performance traps.

## Steps

1. Run [scripts/react-check.sh](./scripts/react-check.sh) (pass a workspace/app directory if inside a monorepo).
2. Audit the changed React/TSX components specifically for:
   - **State & `useEffect` hygiene:**
     - `useEffect` synchronizing derived state that should be computed directly during render.
     - Effects missing cleanup (`AbortController`, timers, event listeners, subscriptions) or racing on stale async responses.
     - Stale closures in callbacks/listeners or unstable array/index `key` props on reorderable/editable lists.
   - **Completeness of UI states:**
     - Missing loading, empty, error, or disabled-while-submitting states (double-submit bugs!).
     - Optimistic updates without rollback on request failure.
   - **Accessibility & keyboard flow:**
     - Clickable `<div>`/`<span>` instead of `<button>` / `<a>`.
     - Missing accessible labels (`aria-label`, `<label htmlFor>`), broken Tab order, or modals/popovers that trap or lose focus / ignore `Escape`.
   - **Performance & bundle sanity:**
     - Heavy work or giant inline object/context values triggering tree-wide re-renders on hot inputs (typing/scrolling).
     - Pulling in huge libraries for a 5-line helper or unoptimized media assets.
3. Skip formatting/naming nits. Report concrete findings with `file:line`, user-visible impact, and smallest fix — or confirm cleanly if the UI code is solid.

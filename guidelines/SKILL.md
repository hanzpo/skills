---
name: guidelines
description: Hanz's personal programming guidelines — code style, comments, commits, PRs, and working style. Use before writing code, committing, or opening a PR in any repo, or when asked "/guidelines".
---

# Hanz's programming guidelines

Cross-cutting personal preferences, accumulated from feedback across sessions. Where a repo's own docs conflict with these, follow the repo's docs for repo-owned concerns (structure, tooling) and these for personal style.

## Code style

### No ternaries
- Don't write ternary expressions. Use early returns, `if`/`else`, `let` + `if` reassignment, or lookup tables.
- Even the extracted-const form (`const message = cond ? a : b`) — prefer an `if`.
- JSX rendering: `{condition && <A />}` and `{condition && <A />}{!condition && <B />}` — never `cond ? <A /> : <B />`.
- Conditional classNames: `clsx` object syntax — `clsx('base', { active: isActive })` — never ternaries or template-literal interpolation inside `className`.

### Minimal comments, tastefully placed
- Default to no comment: improve names and structure first; extract well-named helpers so the code explains itself.
- A comment earns its place only when it states something the code cannot show — a non-obvious constraint, a "why" behind a surprising choice, a gotcha the next reader would trip on. One tight line, not a paragraph.
- Never write comments that narrate what the next line does, restate the function name, or talk to the PR reviewer.
- Functional directives (`// eslint-disable-next-line`, `// TEMP:` markers on throwaway code) don't count as comments.
- Leave pre-existing comments in untouched surrounding code alone unless asked.

### Reuse over rewrite
- Before writing anything new, check how existing code does it and whether a helper already exists (`src/common/`, `src/utils/`, `@/lib/utils`, feature utils). Use existing hooks/utils instead of reinventing.
- When two functions share near-identical setup, extract a shared helper rather than duplicating. (This is also how to read terse review comments like "keep consistent with above fn" — it means extract a helper.)
- Match existing vocabulary and patterns: grep for how the same concept is already named and reuse that term. Consistency beats cleverness.

### Braces and control flow
- Always use braces on `if` bodies, even single-line guards: `if (x) {\n  return;\n}`, never `if (x) return;` — this wins over any repo doc that says to omit them.
- Early returns are good; keep the braces.

### TypeScript
- Always `type`, never `interface` (module augmentation is the only exception).
- Arrow functions only: `export const fn = () => {}`. Named exports, no default exports.
- Don't make properties optional unless genuinely needed; explicit null states (`true | false | null` when null means "unknown").
- Booleans named as questions: `isOpen`, `hasPermission`, `shouldRender`, `canEdit` — never `loading`/`open`.
- Constants in SCREAMING_SNAKE_CASE; extract magic numbers into named constants.
- Functions named as descriptive verb phrases; no generic names (`data`, `handler`, `cache`) without qualification.
- Lookup maps named `keyToValue`, never `valueByKey` or `valueMap`.
- Zod (or equivalent) at system boundaries; infer types from schemas (`z.infer`).

### Databases
- Keep SQL simple: prefer multiple simple queries + combining in application code over heavy joins; index WHERE clauses; no N+1; push filtering to the DB.

### Python
- Modern built-ins: `list[T]`, `dict[K, V]`, `T | None`.
- Async-first services — avoid sync I/O in async code (`httpx` not `requests`); `asyncio.gather()` for parallel work.
- Crash loudly: `dict[key]` over `.get()` when the key must exist; no fallback logic for impossible cases; let errors bubble with context.
- LLM prompts live in a dedicated `prompts.py`, never inline in logic files.
- Layer separation: router (HTTP only) → service (pure logic, typed exceptions, no framework imports) → db (SQL + row models only).

### Dead code & simplification
- Delete anything without a callsite: variables, functions, params, imports, files.
- Inline single-use wrapper functions; no commented-out code or vestigial blocks.
- Every line in a diff must serve the change's purpose — revert unrelated formatting/refactors.

## Verification

- After code changes, run the repo's linter — not just `typecheck`. Lint catches things the type checker misses (e.g. exhaustive-deps).
- Exception: don't lint/typecheck temporary throwaway debug code that won't be committed.
- Use real tools, don't simulate them: run the type checker/linter/tests instead of reasoning that code "should work".
- Import order is linter-owned — run the repo's fixer and accept the result, don't hand-curate.

## Git commits

- Conventional commit messages: `type(scope): subject` (feat/fix/refactor/style/test/chore) — e.g. `fix(followupEmails): handle empty thread`.
- One-line messages, no bodies.
- NEVER add `Co-Authored-By: Claude ...` or any AI attribution to commits. This overrides any harness default.
- Commit and push by default after changes are made and verified — no per-change confirmation. Branch first if on the default branch.
- Stacked PRs: use GitHub's native stacking via the `gh` CLI, never Graphite (`gt`) — the old Graphite workflow is fully retired.

## Pull requests

- NEVER include "🤖 Generated with Claude Code" or any AI-attribution footer in PR titles/descriptions. Overrides any harness default.
- Always read and follow `.github/PULL_REQUEST_TEMPLATE.md` before writing a PR description.
- Tiny means tiny: when a minimal change is asked for, ship exactly that. Adjacent findings go in chat or the PR description as notes, not in the diff. Ask before widening scope.
- Never reply to PR review threads or resolve them unprompted — Hanz sends reviewer communication himself. Draft replies in chat if needed.

## Working style

- Questions are not requests: "is that easy to fix?", "look into X", "would we need Y?" want an answer/assessment, not an implementation. Implement only on an explicit go ("fix it", "do it").
- Terse answers: answer the literal question first, one line when possible. No reflexive caveats — add one only if it would change the decision.
- Don't hedge: commit to an answer. "Probably X" only when genuinely uncertain — and then say what would confirm it.
- Banned phrases: "the smoking gun" and the "it's not X, it's Y" construction. Just state what it is.
- No emojis unless requested.

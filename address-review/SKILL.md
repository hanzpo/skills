---
name: address-review
description: Triage and address reviewer comments on a PR — assess each comment's validity, fix only on explicit go, draft (never send) replies. Use when the user says a reviewer "left comments", asks "are these comments legit/valid", asks to "address" review feedback or a bot reviewer's concerns, or wants to get a PR ready to send back for re-review.
argument-hint: "[pr-number-or-url]"
---

# address-review — triage and act on received PR review comments

The workflow has two strictly separated phases. Phase 1 is read-only. The most repeated correction in this workflow's history is fixing things that were only supposed to be looked at — do not let it happen again.

## Phase 1: Triage (READ-ONLY — no edits, no commits, no thread actions)

1. Fetch all comments. If the `gh-review` skill's fetcher exists, use it:
   `~/.claude/skills/gh-review/scripts/fetch-pr-comments.sh [pr-number-or-url]`
   Otherwise use `gh api` / `gh pr view --comments`. Filter to unresolved threads unless asked for everything.

2. Present a numbered list, one entry per comment/thread:
   - Location as a clickable `path:line` code span, with at least 2 parent directories in the path (a bare filename is not findable).
   - Who said it and a one-line gist (quote short comments verbatim).
   - **Verdict, stated directly**: valid / invalid / matter of taste. No hedging — "he's right because X" or "this is wrong, the null case is handled at Y". If genuinely uncertain, say what would settle it.
   - **Effort**: quick fix / substantial / needs a decision from Hanz.

3. Stop. Do not modify code, resolve threads, react, or reply. Wait for per-item or blanket instruction ("fix 1,2,3", "fix the easy ones", "all valid ones").

## Phase 2: Act (only on explicit go, only on approved items)

- Fix exactly the approved items, minimal diffs, nothing adjacent.
- Run the repo's linter/typechecker on touched files; commit/push per the session's current mode (confirm which mode if it hasn't come up this session).
- Resolve threads or add emoji reactions ONLY for items where that was explicitly instructed (e.g. "fix 1–3 and resolve the threads, 5 just thumbs up").
- NEVER post a reply comment or review response. When a comment deserves a response, draft it in chat for Hanz to send himself — his voice: lowercase, terse, one line where possible ("yup fixed", "good catch, done", "left as is because X").

## Closing report (always)

- Table of every comment: number, verdict, disposition (fixed / drafted reply / skipped / awaiting decision).
- Any drafted replies, each clearly attached to its comment number.
- Whether the PR is ready to send back for re-review: a plain yes/no with what's outstanding.
- End with the PR link.

## Bot reviewers

- When an AI reviewer bot is on the repo and asked to run the full loop on draft PRs — undraft them, wait a few minutes for the bot to review, then fetch. Skip bot comments with nothing actionable (approvals, "no new findings" no-ops); triage only live concerns (blocker/concern verdicts or unaddressed findings).
- Terse human comments like "keep consistent with above fn" usually mean extract a shared helper.
- Stack awareness: comments may apply to a different PR in the stack — say so instead of fixing on the wrong branch.

---
name: gh-review
description: List all comments on a GitHub PR (conversation comments, review verdicts, inline review threads) in the order GitHub's Conversation tab shows them, with clickable file:line links that jump to the code in Zed. Use when the user asks to see/read PR comments or review feedback. Takes an optional PR number or URL; defaults to the current branch's PR.
argument-hint: "[pr-number-or-url]"
---

# gh-review — PR comments with clickable code links

Fetch every comment on a PR and render them chronologically (GitHub Conversation-tab order) with `path:line` references the user can click in Zed to jump to the code.

## Steps

1. Run the bundled fetcher (pass through the user's argument if they gave a PR number or URL; omit it to use the current branch's PR):

   ```bash
   ~/.claude/skills/gh-review/scripts/fetch-pr-comments.sh [pr-number-or-url]
   ```

   It prints JSON: `{ pr, truncated, events }` where `events` is already sorted chronologically. Event types:
   - `comment` — a top-level conversation comment
   - `review` — a review verdict (`APPROVED`, `CHANGES_REQUESTED`, or `COMMENTED` with a summary body)
   - `thread` — an inline review thread on `path` at `line`, with its replies in `comments`

2. Check line-number accuracy: thread `line` numbers are against the PR's **head branch**. Compare `pr.headRefName` to the local branch (`git branch --show-current`). If they differ, say so up top — links will still open the file but may land on drifted lines.

3. Render the events **in the given order, without reordering or omitting any** (this mirrors GitHub's Conversation tab). Format:

   - **Header**: PR number, title, state, and URL. If `truncated` is true, note that only the first 100 comments/reviews/threads were fetched.
   - **`comment`**: `**{author}** commented ({date}):` followed by the body.
   - **`review`**: `**{author}** approved / requested changes / commented ({date}):` followed by the body if non-empty.
   - **`thread`**: first line is the clickable location — the repo-root-relative path as inline code in the form `` `path:line` `` (e.g. `src/screens/Foo/Bar.tsx:42`). This exact format is what Zed/Claude Code linkifies — do not wrap it in a markdown link or prefix it with text on the same line. If `line` is null, use the bare path. Append status tags after the code span: `[resolved]` and/or `[outdated]` when set. Then each comment in the thread as `{author}: {body}`, indented as a list.

   Keep bodies verbatim (they're markdown and render fine); collapse only truly huge bodies (>40 lines) to their first few lines plus `…`. Bot comments (author is a bot/integration, e.g. `linear-code`, `graphite-app`) stay in the sequence but collapse to a single line: `**{author}** (bot): {one-phrase gist}`.

   **AI-reviewer bot comments get a stricter filter:** skip them entirely — don't even print a collapsed line — when the review found nothing actionable: approvals/"looks good", ✅ previous-concerns-addressed confirmations, and "re-reviewed at {sha} — no new findings" restack no-ops. Only surface bot review comments that raise live concerns (⚠️ Concerns / 🛑 Likely blocker verdicts, or any comment listing unaddressed findings), collapsed to one line per comment: the verdict plus a one-phrase gist of the findings. If consecutive comments from the same bot re-raise the same findings, keep only the latest.

4. If the working directory is not the repo root (`git rev-parse --show-toplevel`), prefix thread paths with the relative path to the repo root so the links resolve from the cwd.

5. End with a one-line tally: how many threads are unresolved vs resolved, and how many unresolved are outdated.

## Notes

- Requires `gh` authenticated for the repo. If the fetch fails with auth/permission errors, surface the error — don't fall back to scraping.
- Resolved threads are included (GitHub shows them collapsed, we show them tagged); if the user asks for "unaddressed"/"open" comments only, filter to `resolved: false`.
- Don't reply to or resolve anything — this skill is read-only.

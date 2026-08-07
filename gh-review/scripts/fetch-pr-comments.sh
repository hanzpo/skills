#!/usr/bin/env bash
# Fetch all comments on a PR (conversation comments, review summaries, inline
# review threads) and emit them as JSON sorted in GitHub Conversation-tab order.
# Usage: fetch-pr-comments.sh [pr-number-or-url]   (defaults to the current branch's PR)
set -euo pipefail

PR_META=$(gh pr view ${1:+"$1"} --json number,url,title,headRefName,state)
PR_URL=$(jq -r .url <<<"$PR_META")
OWNER=$(cut -d/ -f4 <<<"$PR_URL")
REPO=$(cut -d/ -f5 <<<"$PR_URL")
PR_NUMBER=$(jq -r .number <<<"$PR_META")

RAW=$(gh api graphql -F owner="$OWNER" -F repo="$REPO" -F pr="$PR_NUMBER" -f query='
query($owner: String!, $repo: String!, $pr: Int!) {
  repository(owner: $owner, name: $repo) {
    pullRequest(number: $pr) {
      comments(first: 100) {
        totalCount
        nodes { author { login } createdAt body url }
      }
      reviews(first: 100) {
        totalCount
        nodes { author { login } state submittedAt body url }
      }
      reviewThreads(first: 100) {
        totalCount
        nodes {
          isResolved
          isOutdated
          path
          line
          originalLine
          comments(first: 50) {
            nodes { author { login } createdAt body url }
          }
        }
      }
    }
  }
}')

jq -n --argjson meta "$PR_META" --argjson raw "$RAW" '
  $raw.data.repository.pullRequest as $pr |
  {
    pr: $meta,
    truncated: (
      [$pr.comments, $pr.reviews, $pr.reviewThreads]
      | map(select(.totalCount > 100)) | length > 0
    ),
    events: (
      [
        ($pr.comments.nodes[] | {
          type: "comment",
          at: .createdAt,
          author: .author.login,
          body,
          url
        }),
        ($pr.reviews.nodes[]
          | select(.state != "PENDING")
          | select(.body != "" or .state != "COMMENTED")
          | {
            type: "review",
            at: .submittedAt,
            author: .author.login,
            state,
            body,
            url
          }),
        ($pr.reviewThreads.nodes[]
          | select((.comments.nodes | length) > 0)
          | {
            type: "thread",
            at: .comments.nodes[0].createdAt,
            path,
            line: (.line // .originalLine),
            resolved: .isResolved,
            outdated: .isOutdated,
            url: .comments.nodes[0].url,
            comments: [.comments.nodes[] | {author: .author.login, at: .createdAt, body}]
          })
      ] | sort_by(.at)
    )
  }
'

#!/usr/bin/env bash
# Fetch everything needed to verify review comments on a pull request (read-only).
#
# Usage: fetch-pr-review.sh <PR number>
# Run inside the repository directory: gh fills {owner}/{repo} from it.
#
# Output (JSON, two sections):
#   == pull_request ==   PR metadata, review bodies and conversation comments
#   == review_threads == review threads with all replies, every page (array of pages)
set -euo pipefail

pr="${1:-}"
if [[ ! "$pr" =~ ^[0-9]+$ ]]; then
  echo "usage: $(basename "$0") <PR number>" >&2
  exit 2
fi

echo "== pull_request =="
gh api graphql -F owner='{owner}' -F repo='{repo}' -F number="$pr" -f query='
query($owner: String!, $repo: String!, $number: Int!) {
  repository(owner: $owner, name: $repo) {
    pullRequest(number: $number) {
      number title body state isDraft url headRefOid
      author { login }
      reviews(first: 100) {
        totalCount
        nodes { author { login __typename } state body submittedAt url }
      }
      comments(first: 100) {
        totalCount
        nodes { author { login __typename } body createdAt url }
      }
    }
  }
}'

echo
echo "== review_threads =="
gh api graphql --paginate --slurp -F owner='{owner}' -F repo='{repo}' -F number="$pr" -f query='
query($owner: String!, $repo: String!, $number: Int!, $endCursor: String) {
  repository(owner: $owner, name: $repo) {
    pullRequest(number: $number) {
      reviewThreads(first: 100, after: $endCursor) {
        totalCount
        pageInfo { hasNextPage endCursor }
        nodes {
          isResolved isOutdated path line originalLine startLine originalStartLine diffSide
          comments(first: 100) {
            totalCount
            nodes { author { login __typename } body createdAt url originalCommit { oid } }
          }
        }
      }
    }
  }
}'

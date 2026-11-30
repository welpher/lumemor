#!/usr/bin/env bash
# Apply main's branch protection through the API, reproducibly.
#
# The rule set (docs/rules/commits-and-process.md, "Public-repo CI
# discipline"):
#
# - every change lands through a pull request (0 required approvals:
#   the maintainer may merge their own PR, but not push straight to
#   main);
# - the five PR checks must be green: web, i18n, openapi, secrets,
#   server-pr. The context matched is the JOB name (jobs.<id>.name),
#   not the workflow name — rename a job and you have renamed the
#   check. All five workflows run on every pull request, without path
#   filters: a required check that never reports leaves the PR waiting
#   forever;
# - no force pushes, no branch deletion;
# - the rules bind administrators too -- the discipline is the machine,
#   not the habit.
#
# Usage: scripts/protect-main.sh [owner/repo]
# Re-running is idempotent; print the resulting state by reading
# repos/{repo}/branches/main/protection afterwards.

set -euo pipefail

repo=${1:-$(gh repo view --json nameWithOwner --jq .nameWithOwner)}

echo "protecting ${repo}:main" >&2

payload=$(cat <<'JSON'
{
  "required_status_checks": {
    "strict": false,
    "checks": [
      {"context": "web"},
      {"context": "i18n"},
      {"context": "openapi"},
      {"context": "secrets"},
      {"context": "server-pr"}
    ]
  },
  "enforce_admins": true,
  "required_pull_request_reviews": {
    "dismiss_stale_reviews": true,
    "require_code_owner_reviews": false,
    "required_approving_review_count": 0
  },
  "restrictions": null,
  "required_linear_history": false,
  "allow_force_pushes": false,
  "allow_deletions": false,
  "block_creations": false,
  "required_conversation_resolution": true,
  "lock_branch": false,
  "allow_fork_syncing": false
}
JSON
)

printf '%s' "$payload" | gh api \
  --method PUT \
  -H "Accept: application/vnd.github+json" \
  "repos/${repo}/branches/main/protection" \
  --input - >/dev/null

gh api "repos/${repo}/branches/main/protection"
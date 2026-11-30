#!/usr/bin/env bash
# Repository CI policy: the mechanical rules that keep the PR gate free,
# safe for fork pull requests, and impossible to weaken by accident.
#
# The rules (docs/rules/commits-and-process.md, "Public-repo CI
# discipline"):
#
#   1. every `uses:` names a full 40-hex commit sha (plus a `# vX.Y.Z`
#      comment for humans) -- a moved tag must never change what runs;
#   2. a workflow triggered by `pull_request` never references
#      `secrets.` -- fork PRs receive no secrets, so any reference
#      turns every outside contribution red;
#   3. `pull_request_target` appears nowhere -- it runs with the base
#      repository's privileges, the classic privilege-escalation door;
#   4. every workflow declares `permissions:` (least privilege) and
#      `concurrency:` (a superseded run is cancelled, not queued).
#
# Runs as one of the required checks in the web workflow's PR job.
# Exit 0 = all rules hold; exit 1 = at least one violation, listed.

set -euo pipefail

cd "$(dirname "$0")/.."

workflows=(.github/workflows/*.yml .github/workflows/*.yaml)
violations=0
checked=0

fail() {
  printf 'ci-policy: %s\n' "$*" >&2
  violations=$((violations + 1))
}

for wf in "${workflows[@]}"; do
  [ -e "$wf" ] || continue
  checked=$((checked + 1))

  # Rule 1: every `uses:` is a pinned commit sha. A local action
  # (`uses: ./...`) has no upstream to move and is allowed; anything
  # fetched remotely must be 40 hex characters.
  while IFS= read -r line; do
    lineno=${line%%:*}
    rest=${line#*:}
    ref=$(printf '%s\n' "$rest" | sed -E 's/^[[:space:]]*uses:[[:space:]]*//; s/[[:space:]]+$//')
    # Strip a trailing `# vX.Y.Z` comment before validating the ref.
    ref=${ref%%[[:space:]]#*}
    if [[ "$ref" == ./* ]]; then
      continue
    fi
    if ! printf '%s\n' "$ref" | grep -qE '^[^@[:space:]]+@[0-9a-f]{40}$'; then
      fail "${wf}:${lineno}: uses: '${ref}' is not a 40-hex commit sha"
    fi
  done < <(grep -nE '^[[:space:]]*uses:' "$wf" || true)

  # Rule 3: no pull_request_target anywhere.
  if grep -nE '(^|[[:space:]])pull_request_target([[:space:]]|:|$)' "$wf" >/dev/null; then
    fail "${wf}: pull_request_target is forbidden"
  fi

  # Rule 4: top-level permissions and concurrency.
  if ! grep -qE '^permissions:' "$wf"; then
    fail "${wf}: missing top-level permissions: block"
  fi
  if ! grep -qE '^concurrency:' "$wf"; then
    fail "${wf}: missing top-level concurrency: block"
  fi

  # Rule 2: a pull_request-triggered workflow must not read secrets.
  pr_triggered=0
  if grep -qE '^on:.*pull_request([,[:space:]]|$)' "$wf"; then
    pr_triggered=1
  elif awk '
      /^on:[[:space:]]*$/ { in_on = 1; next }
      in_on && /^[^[:space:]]/ { in_on = 0 }
      in_on && /^[[:space:]]+pull_request(:|[[:space:]])/ { found = 1 }
      END { exit found ? 0 : 1 }
    ' "$wf"; then
    pr_triggered=1
  fi
  if [ "$pr_triggered" -eq 1 ]; then
    if grep -nE 'secrets\.' "$wf" >/dev/null; then
      fail "${wf}: reads secrets.* in a pull_request-triggered workflow (fork PRs would fail)"
    fi
  fi
done

if [ "$violations" -gt 0 ]; then
  printf 'ci-policy: %d violation(s)\n' "$violations" >&2
  exit 1
fi

printf 'ci-policy: all rules hold across %d workflow(s)\n' "$checked"
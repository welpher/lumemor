# Commits, PRs, and process

## Commits

Conventional style, present tense, one decision per commit:
`feat:`, `fix:`, `docs:`, `ci:`, `test:`. The subject states the decision,
the body (when needed) carries the reasoning. All-English (the iron rule).

## The PR flow

1. Branch per block (`e6-album-autonomy`, `web-interface-debt`); tasks land
   serially on it.
2. Each task: implement → gates on the final tree → report at
   `.superpowers/sdd/<block>/task-N-report.md` (the commit hash, the
   contract surface, the test pins with evidence, the gates' quoted output
   lines, every deviation with its reasoning).
3. ONE independent review per branch (findings with file:line, verdict,
   merge recommendation); fix loop if required.
4. PR → the machine gate **by tier** + the per-PR CI thread (openapi,
   i18n, web — the outside-in check) → **merge commit** (not squash —
   the block's commits are the history) → dogfood rebuild. **Feature
   tiers** (contract changes, server semantics, cross-surface work,
   new surfaces) run `make ci-local` — the full cold reproduction;
   **mechanical tiers** (visual sweeps, format/comment/docs/config,
   i18n-only) run the fast four (`web-check` + `docker-lint` +
   `api-check` + `check_i18n`) — the cold containers guard inputs
   (the lockfile, the server code, the contract) those diffs never
   touch. The tier call rides the plan's own review-tier pin; a
   mechanical block whose diff surprises into those inputs is
   reclassified and re-gated. The two heavy workflows (e2e, and the
   server's full tier) run on demand and on a monthly schedule, not
   per-PR; the acceptance tier keeps its own fresh-lifetime
   discipline.

## Public-repo CI discipline

The repository is public: outside contributors' pull requests must be
able to go green, and no workflow may hand a fork more privilege than a
read-only checkout. `main` is protected by the API, not by habit.

- **The five required checks** on `main`: `web`, `i18n`, `openapi`,
  `secrets`, `server-pr`. A pull request cannot merge without them;
  administrators are bound too; force pushes and branch deletion are
  off. `scripts/protect-main.sh` applies the rule set (idempotent — re-run
  it after changing a check name).
- **Required checks need a status on every PR.** A workflow filtered out
  by `paths:` reports *nothing*, and the required check then waits
  forever. The four required-check workflows therefore run on every
  `pull_request`; do not add path filters to them. (The push-side filters
  and the `e2e` schedule are unaffected.)
- **The required context is the JOB name, not the workflow name.**
  `jobs.<id>.name` is what branch protection matches; renaming a job is
  renaming the check. Re-run `scripts/protect-main.sh` after any rename.
  A required check that does not exist on the default branch yet cannot
  be satisfied, and a pull request that ran before the check existed does
  not grow it retroactively — it picks the new set up on its next run
  (a push, `gh pr update-branch`, or reopen). Land the workflow, then let
  the open PR re-run; never leave protection requiring a check no branch
  can produce. The first pull request after this rule landed reported all
  five contexts (2026-11-30).
- **Every `uses:` names a 40-hex commit sha** with a `# vX.Y.Z` comment.
  A tag is a moving pointer; a sha is not. `scripts/ci-policy.sh` fails
  on any unpinned ref and runs as part of the `web` check.
- **Fork safety.** A `pull_request`-triggered workflow must not reference
  `secrets.` — forks receive none, so any reference turns every outside
  PR red. `pull_request_target` is forbidden outright; if it ever becomes
  necessary it needs read-only permissions, no checkout of fork code,
  and the reason written in the workflow.
- **Least privilege.** Every workflow declares `permissions:` (default
  `contents: read`; a wider grant gets its own comment) and
  `concurrency:` with `cancel-in-progress` (a superseded run is
  cancelled, not queued).
- **The server's two tiers.** `server-pr` (every PR and main push) is the
  light path: web build, `go vet`, `go build`, and the unit tests of the
  packages that need no database container and no ML/ffmpeg fixtures.
  The full tier (dispatch + monthly) runs lint, the whole suite, the
  sqlc drift check and the build. Both tiers share one job definition;
  the package list of the PR tier is explicit and moves a package to the
  full tier the moment it gains a container-backed test.
- **Third-party bytes are hosted here.** The ONNX Runtime shared
  libraries ship as assets of this repository's
  `deps-onnxruntime-1.31.0` release (MIT; see
  `docker/third_party/onnxruntime.LICENSE`), with per-architecture
  sha256 pins in `docker/server.Dockerfile` and `server.yml`. Mirror
  overrides are allowed; the pins are not.
- **Budget.** Keep the caches under the 10 GB repository allowance (the
  setup actions' own `cache` keys cover pnpm and go), e2e failure
  artifacts at 7 days, and the PR tier under 15 minutes — when it grows,
  cut scope, do not raise the budget.

## The gate checklist (quote output lines in reports)

```
make ci-local        # the feature-tier merge gate: the full set, cold
                     # (ephemeral web container, cache-less server
                     # container, codegen drift twice, locales)
                     # mechanical tiers run the fast four below
make web-check        # format:check + eslint + svelte-check 0/0 + the unit suite
make docker-lint      # gofmt/vet/golangci in the container
make docker-test      # the full server suite
make api-lint         # the contract lints (spectral validates the examples
                     # against the schema -- required fields must reach them)
make api-check        # clean-tree regeneration: zero drift,
                     # plus the contract-vs-code check. Needs Node + Dart
                     # (the mobile client's build_runner leg); CI's openapi
                     # job installs both -- on a machine without Dart run
                     # `make contract-check` and let CI check the drift
python3 scripts/check_i18n.py
```

Plus the **e2e hard rule** when the diff touches `web/e2e/**` or exercised
product code: the affected specs run against a real stack, one fresh
lifetime per spec (the 409 trap), the dogfood stopped first and restored
last.

## What reviews check (the recurring focus)

- The semantic pins' faithfulness (contract → code, traced).
- The refusal matrices (role/lock/ownership gates — both the happy arm and
  every refusal).
- Removal thoroughness (grep to zero for anything the block retires).
- Honest-report semantics (set writes, idempotency, event discipline).
- House discipline: all-English (with the AGENTS.md exemption classes),
  banned names, i18n parity, icon-first, the comment voice.
- Gate lines re-run by the reviewer, not trusted from the report.

The house-discipline greps a review runs on the diff's added lines:

```
# the no-other-project-comparison discipline: comparisons to other photo
# projects stay out of the added lines entirely (no names, no euphemisms,
# no borrowed authority); the review greps for them and expects zero
# added-line hits
# CJK scan of added lines -- only the exemption classes may carry it
```

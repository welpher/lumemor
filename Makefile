# Root Makefile for lumemor development tasks.

# sqlc is pinned so that regenerating the committed code under
# server/internal/db/gen is deterministic; bump deliberately.
SQLC_VERSION ?= v1.31.1

# API toolchain versions are pinned for the same reason: regenerating the
# committed artifacts under server/internal/api/gen and openapi/generated
# must be byte-identical; bump deliberately. The openapi-generator (Java)
# release is pinned separately by openapitools.json in the repo root.
OAPI_CODEGEN_VERSION ?= v2.8.1
OPENAPI_TYPESCRIPT_VERSION ?= 7.13.0
OPENAPI_GENERATOR_CLI_VERSION ?= 2.42.0
SPECTRAL_VERSION ?= 6.17.0

# Regenerate the sqlc code (committed under server/internal/db/gen) from
# server/sqlc.yaml.
.PHONY: sqlc-gen
sqlc-gen:
	cd server && go run github.com/sqlc-dev/sqlc/cmd/sqlc@$(SQLC_VERSION) generate

# Lint the API contract (openapi/lumemor.yaml) against the .spectral.yaml
# ruleset.
.PHONY: api-lint
api-lint:
	npx --yes @stoplight/spectral-cli@$(SPECTRAL_VERSION) lint openapi/lumemor.yaml

# Regenerate every API artifact from openapi/lumemor.yaml:
# - Go server interface + types (server/internal/api/gen, config in
#   openapi/codegen/go.yaml)
# - TypeScript types (openapi/generated/web/api.d.ts)
# - Dart client package (openapi/generated/mobile, config in
#   openapi/codegen/mobile.yaml)
#
# The artifacts are committed; run from the repository root.
#
# The Dart client is a built_value package: the generator emits the model
# and API sources, but every one of them declares `part '*.g.dart'`, and
# those parts are produced by build_runner, not by the generator. So the
# Dart leg is two steps -- generate, then build -- and the build output is
# committed with the rest (a package without its parts does not analyze,
# let alone compile; that was the state until this leg existed).
#
# The build needs no --delete-conflicting-outputs: the directory is emptied
# before the generator writes it, so there is never a stale output to
# conflict with (the pinned build_runner ignores that flag anyway).
#
# pub get network: pub.dev, or the host proxy on a restricted network.
# The package's pubspec.lock is committed (unlike the generated .gitignore's
# default for a library package) because the generator's pubspec says
# `build_runner: any`: without the lock, a later resolution could emit
# different *.g.dart bytes from the same contract and turn the drift check
# red for no contract reason. It is preserved across the sweep below so a
# regeneration re-uses the pinned toolchain; a deliberate bump re-resolves
# and lands as a diff in that file.
.PHONY: api-gen
api-gen:
	@command -v dart >/dev/null 2>&1 || { \
		echo "api-gen: the Dart SDK is required for the mobile client's build_runner leg" >&2; \
		echo "  (CI's openapi job installs it via dart-lang/setup-dart); without it run make contract-check" >&2; \
		echo "  and let the openapi job check the generated drift." >&2; \
		exit 1; \
	}
	go run github.com/oapi-codegen/oapi-codegen/v2/cmd/oapi-codegen@$(OAPI_CODEGEN_VERSION) \
		-config openapi/codegen/go.yaml openapi/lumemor.yaml
	cd server && go mod tidy
	npx --yes openapi-typescript@$(OPENAPI_TYPESCRIPT_VERSION) \
		openapi/lumemor.yaml -o openapi/generated/web/api.d.ts
	@if [ -f openapi/generated/mobile/pubspec.lock ]; then \
		mv openapi/generated/mobile/pubspec.lock openapi/generated/mobile.pubspec.lock; \
	fi
	rm -rf openapi/generated/mobile
	npx --yes @openapitools/openapi-generator-cli@$(OPENAPI_GENERATOR_CLI_VERSION) generate \
		-g dart-dio -i openapi/lumemor.yaml -o openapi/generated/mobile \
		-c openapi/codegen/mobile.yaml
	@if [ -f openapi/generated/mobile.pubspec.lock ]; then \
		mv openapi/generated/mobile.pubspec.lock openapi/generated/mobile/pubspec.lock; \
	fi
	cd openapi/generated/mobile && \
		dart pub get && \
		dart run build_runner build

# The contract-vs-code check: the yaml and the handlers must state the same
# (status, code) pairs, the same event catalog and the same response media
# types. It rides api-check, so the openapi job runs it on every PR.
.PHONY: contract-check
contract-check:
	scripts/contract-check.py

# Verify that the committed generated artifacts match a fresh regeneration,
# and that the contract still agrees with the code.
.PHONY: api-check
api-check: api-gen contract-check
	git diff --exit-code
	@if git status --porcelain -- openapi/generated server/internal/api/gen | grep -q .; then \
		echo "generated artifacts drifted: untracked or changed files"; \
		exit 1; \
	fi

# --- Web app (SvelteKit) ----------------------------------------------------
#
# The web client is a pure SvelteKit single-page app under web/:
# adapter-static builds it into web/build (the index.html app shell
# plus the content-hashed _app/ assets), and web-build then stages that
# output into server/internal/web/dist, where the Go embed directive
# picks it up. The staged tree is never committed: a Go build without a
# prior web-build fails at the embed directive ("no matching files
# found") -- that loud failure is intentional and pins the build order,
# so CI runs the web build before the Go build.

# Install the web toolchain and its dependencies with pnpm. The
# lockfile is committed; pnpm freezes it automatically in CI.
.PHONY: web-install
web-install:
	cd web && pnpm install

# Check the web app: the machine layer's full gate -- prettier
# (format:check), eslint, svelte-check, vitest. Mirrors the Go
# side's gate shape (gofmt -> vet -> golangci-lint -> test). The
# CI gate for web changes.
.PHONY: web-check
web-check:
	cd web && pnpm run format:check
	cd web && pnpm run lint
	cd web && pnpm run check
	cd web && pnpm run test

# Build the web app and stage the output for the Go embed. Must run
# before any step that compiles the server (go build, go test,
# docker-test, docker-lint, the compose image build). The docker-test
# and docker-lint targets below declare that dependency outright:
# their containers bind-mount this repository and compile the server
# inside, so a missing dist would fail them at the embed directive
# and -- worse -- a stale one would silently pass. The declared
# dependency keeps both loud and fresh; the compose image build needs
# no such line because its own Node stage builds the app hermetically.
.PHONY: web-build
web-build:
	cd web && pnpm run build
	rm -rf server/internal/web/dist
	cp -R web/build server/internal/web/dist

# --- Development/test container --------------------------------------------
#
# The media toolchain (libvips, exiftool, ffmpeg) lives in the dev
# container, not on the host. docker-test builds the image from
# docker/dev.Dockerfile and runs the full Go test suite inside it with
# the repository bind-mounted at /src, so the image itself carries
# nothing environment-specific.
#
# Mechanics:
# - gocache / gomodcache named volumes keep the build and module caches
#   across runs, so repeat invocations compile incrementally;
# - /var/run/docker.sock is mounted so testcontainers (and the Docker
#   CLI) can start throwaway PostgreSQL containers through the host
#   daemon -- they run as siblings of this container;
# - GOPROXY is read from the HOST's `go env` at run time and passed
#   with -e, keeping the image free of proxy configuration;
# - Networking hint: if a sibling container's published port is not
#   reachable from inside this container (testcontainers derives the
#   host address from the Docker daemon), make the connection go
#   through the host's loopback instead:
#       make docker-test 'TEST_ENV=-e TESTCONTAINERS_HOST_OVERRIDE=host.docker.internal'
#   OrbStack resolves host.docker.internal inside containers. Extend
#   TEST_ENV with further docker run flags as needed.
DEV_IMAGE ?= lumemor-dev
# Extra docker run flags for docker-test, empty by default. Quote the
# whole assignment on the make command line (see the hint above) so the
# shell of the recipe receives the flags as one expansion.
TEST_ENV ?=
# Optional apt mirror for the dev image build, empty by default
# (upstream Debian). Pass a mirror for networks where deb.debian.org is
# slow or unreachable, e.g.:
#     make docker-test APT_MIRROR=mirrors.tuna.tsinghua.edu.cn
# Like GOPROXY, it is passed in at build time; the committed image
# carries no mirror configuration.
APT_MIRROR ?=
# Optional override of the onnxruntime release URL the dev image build
# fetches the pinned shared library from (restricted networks can
# point it at a mirror of the same bytes). The per-architecture sha256
# stays pinned in the Dockerfile either way, so anything but the
# release bytes fails the build. Empty keeps the GitHub release URL.
ONNXRUNTIME_URL ?=
# Optional proxy for that download, passed as the predefined
# https_proxy build arg. The value must be reachable from the build
# container -- on a desktop runtime that is
# http://host.docker.internal:7890, not 127.0.0.1. Empty keeps direct
# downloads.
ONNXRUNTIME_PROXY ?=

# The containerized test gate: builds the dev image and runs the full
# Go test suite inside it with the repository bind-mounted at /src.
# Depends on web-build: the embedded SPA is a compile-time input of
# the server (the embed directive), so a clean checkout builds the web
# app first and a stale staged dist can never silently serve the
# containerized suite.
.PHONY: docker-test
docker-test: web-build
	docker build -f docker/dev.Dockerfile \
		--build-arg APT_MIRROR=$(APT_MIRROR) \
		--build-arg GOPROXY=$(shell go env GOPROXY) \
		--build-arg ONNXRUNTIME_URL=$(ONNXRUNTIME_URL) \
		--build-arg https_proxy=$(ONNXRUNTIME_PROXY) \
		-t $(DEV_IMAGE) .
	docker run --rm \
		-v $(CURDIR):/src \
		-w /src/server \
		-v gocache:/root/.cache/go-build \
		-v gomodcache:/go/pkg/mod \
		-v /var/run/docker.sock:/var/run/docker.sock \
		-e GOPROXY=$(shell go env GOPROXY) \
		$(TEST_ENV) \
		$(DEV_IMAGE) \
		go test -p 1 -timeout 20m ./...

# Lint the server inside the dev container: the media package is CGO
# (govips/libvips), so the lint toolchain must run where libvips
# headers exist -- a host without them cannot even compile the package
# being linted. The container carries golangci-lint (pinned to the CI
# version), and the run covers the full Go gate set: gofmt -l (any
# output fails), go vet, then golangci-lint. Depends on web-build for
# the same reason as docker-test (the embed directive is compiled by
# the linter too).
.PHONY: docker-lint
docker-lint: web-build
	docker build -f docker/dev.Dockerfile \
		--build-arg APT_MIRROR=$(APT_MIRROR) \
		--build-arg GOPROXY=$(shell go env GOPROXY) \
		--build-arg ONNXRUNTIME_URL=$(ONNXRUNTIME_URL) \
		--build-arg https_proxy=$(ONNXRUNTIME_PROXY) \
		-t $(DEV_IMAGE) .
	docker run --rm \
		-v $(CURDIR):/src \
		-w /src/server \
		-v gocache:/root/.cache/go-build \
		-v gomodcache:/go/pkg/mod \
		-e GOPROXY=$(shell go env GOPROXY) \
		$(TEST_ENV) \
		$(DEV_IMAGE) \
		sh -c 'unformatted=$$(gofmt -l .); if [ -n "$$unformatted" ]; then echo "gofmt needed on:" $$unformatted; exit 1; fi && go vet ./... && golangci-lint run'

# --- Local CI tier ------------------------------------------------------------
#
# The machine tier's local form: what the per-PR workflows verify,
# reproduced cold on this machine so a merge never waits on a hosted
# runner. Cold means no warm caches: the web suite runs in an
# ephemeral node container (a fresh dependency install; the host's
# node_modules and pnpm store stay untouched, nothing is mounted
# writable), and the server suite runs in the dev container WITHOUT
# the gocache/gomodcache volumes (a fresh module download and a fresh
# compile). The web container copies the web tree minus its generated
# state -- node_modules, build and .svelte-kit are EXCLUDED (the host's
# node_modules is platform-specific: a copied-in store makes the frozen
# install skip re-platforming, and the wrong-architecture native
# bindings crash the suite) -- plus its two repo-root siblings, the
# generated contract types (openapi/) and the locale JSONs (i18n/),
# both reached from the web sources by repo-root-relative paths, so
# the install regenerates what it needs and the type-check, the tests
# and the build see the same tree the host sees. The contract lint, the
# codegen drift checks and the locale
# check run on the host toolchain with the repository tree as the only
# state; the API drift check runs twice -- regenerating twice against
# the committed artifacts is the determinism sample (the same bytes,
# again).
#
# The end-to-end tier is deliberately NOT here: the acceptance chain
# and the Playwright suites keep their own discipline (a fresh compose
# lifetime per spec, the dogfood stopped first and restored last).
#
# The hosted workflows that stay per-PR (openapi, i18n, web) are the
# outside-in thread; the two heavy ones (server, e2e) are dispatched
# on demand and kept from rotting by their monthly schedule.

COLD_WEB_IMAGE ?= node:22
# The cold web step's network reach, two knobs for restricted
# networks: pull the base image through a registry mirror by
# overriding COLD_WEB_IMAGE (e.g. docker.m.daocloud.io/library/node:22
# -- the default carries no mirror configuration, same as APT_MIRROR
# below), and pass the host's forward proxy to the container through
# COLD_WEB_ENV, e.g.
#   make ci-local COLD_WEB_ENV='-e https_proxy=http://host.docker.internal:7890 -e http_proxy=http://host.docker.internal:7890'
# The install itself is capped: a short fetch timeout with few
# retries fails loudly within minutes on an unreachable registry
# instead of crawling for hours inside pnpm's default retry backoff.
COLD_WEB_ENV ?=

.PHONY: ci-local
ci-local: web-build
	@echo "=== ci-local 1/6: the contract lints ==="
	make api-lint
	@echo "=== ci-local 2/6: the web suite, cold (ephemeral node container) ==="
	docker run --rm \
		-v $(CURDIR):/src:ro \
		$(COLD_WEB_ENV) \
		$(COLD_WEB_IMAGE) \
		sh -c 'set -e; corepack enable; mkdir -p /tree/web; tar -C /src/web --exclude=./node_modules --exclude=./build --exclude=./.svelte-kit -cf - . | tar -C /tree/web -xf -; cp -R /src/openapi /tree/openapi; cp -R /src/i18n /tree/i18n; cd /tree/web; pnpm install --frozen-lockfile --fetch-timeout 60000 --fetch-retries 2; pnpm run format:check; pnpm run lint; pnpm run check; pnpm run test; pnpm run build'
	@echo "=== ci-local 3/6: the server suite, cold (dev container, no cache volumes) ==="
	docker build -f docker/dev.Dockerfile \
		--build-arg APT_MIRROR=$(APT_MIRROR) \
		--build-arg GOPROXY=$(shell go env GOPROXY) \
		--build-arg ONNXRUNTIME_URL=$(ONNXRUNTIME_URL) \
		--build-arg https_proxy=$(ONNXRUNTIME_PROXY) \
		-t $(DEV_IMAGE) .
	docker run --rm \
		-v $(CURDIR):/src \
		-w /src/server \
		-v /var/run/docker.sock:/var/run/docker.sock \
		-e GOPROXY=$(shell go env GOPROXY) \
		$(TEST_ENV) \
		$(DEV_IMAGE) \
		sh -c 'unformatted=$$(gofmt -l .); if [ -n "$$unformatted" ]; then echo "gofmt needed on:" $$unformatted; exit 1; fi && go vet ./... && golangci-lint run && go test -p 1 -timeout 20m ./...'
	@echo "=== ci-local 4/6: the API artifacts regenerate without drift (twice: the determinism sample) ==="
	make api-check
	make api-check
	@echo "=== ci-local 5/6: the sqlc output regenerates without drift ==="
	make sqlc-gen
	git diff --exit-code -- server/internal/db/gen
	@if git status --porcelain -- server/internal/db/gen | grep -q .; then \
		echo "sqlc output drifted: untracked or changed files"; \
		exit 1; \
	fi
	@echo "=== ci-local 6/6: the locales agree ==="
	python3 scripts/check_i18n.py
	@echo "ci-local: all green"

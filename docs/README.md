# Workflows

| Workflow | Description |
| :--- | :--- |
| [`actions-lock-verify.yml`](workflows/actions-lock-verify.md) | Verifies `.github/workflows/actions.lock` with `gh actions-lock --verify` |
| [`verify-release-tag.yml`](workflows/verify-release-tag.md) | Verifies release tag SemVer format and reachability from `origin/<target-branch>` |
| [`sync-generated-pr.yml`](workflows/sync-generated-pr.md) | Regenerates and commits derived files (e.g. `NOTICE`, golden snapshots) on eligible bot PRs |
| [`helm-chart-ci.yml`](workflows/helm-chart-ci.md) | Runs `helm lint --strict`, `ct lint`, and `ct install` on a `kind` cluster |
| [`helm-chart-snapshot.yml`](workflows/helm-chart-snapshot.md) | Generates Helm chart manifests and compares against golden snapshots |
| [`helm-chart-release.yml`](workflows/helm-chart-release.md) | Releases Helm charts via `chart-releaser` and pushes OCI packages to GHCR |
| [`goreleaser-release.yml`](workflows/goreleaser-release.md) | Builds and publishes GitHub Releases with GoReleaser v2 (`actions/setup-go`) |
| [`goreleaser-mise-release.yml`](workflows/goreleaser-mise-release.md) | Builds and publishes GitHub Releases with GoReleaser v2 (`jdx/mise-action`) |
| [`go-ci.yml`](workflows/go-ci.md) | Runs Go `lint`, `test`, `build`, and `govulncheck` with `actions/setup-go` |
| [`go-mise-ci.yml`](workflows/go-mise-ci.md) | Runs Go `lint`, `test`, `build`, and `govulncheck` with `jdx/mise-action` |
| [`rust-ci.yml`](workflows/rust-ci.md) | Runs Rust `lint`, `test`, `build`, and `cargo audit` with `Swatinem/rust-cache` |
| [`rust-mise-ci.yml`](workflows/rust-mise-ci.md) | Runs Rust `lint`, `test`, `build`, and `cargo audit` with `jdx/mise-action` and `Swatinem/rust-cache` |
| [`rust-release.yml`](workflows/rust-release.md) | Builds Rust release binaries for configurable `os`/`arch` and publishes GitHub Releases (`rustup`) |
| [`rust-mise-release.yml`](workflows/rust-mise-release.md) | Builds Rust release binaries for configurable `os`/`arch` and publishes GitHub Releases (`jdx/mise-action`) |
| [`python-uv-ci.yml`](workflows/python-uv-ci.md) | Runs Python CI using `astral-sh/setup-uv`, `uv sync`, and configurable checks |
| [`emacs-ci.yml`](workflows/emacs-ci.md) | Runs Emacs Lisp CI (`batch-byte-compile`, ERT, or custom test command) across Emacs versions |

## Smoke Tests

This repository verifies the Go, Rust, Python CI, and `verify-release-tag` workflows—as well as the `actions/shellcheck` and `actions/verify-release-tag` composite actions—against fixtures under `tests/fixtures/` (see `.github/workflows/smoke-test.yml`). Fixtures are not meant for callers to use.

## Composite Actions

See [Composite Actions](actions/README.md) for `setup-go`, `setup-rust`, `shellcheck`, `setup-buildx`, and `verify-release-tag`.

## Security Notes for Callers

- **Pin references**: Pin workflow references to a specific release tag (e.g. `@v0.17.0`) or full commit SHA. When calling `sync-generated-pr.yml` with `app-private-key`, prefer pinning to a full commit SHA because `gh actions-lock` does not lock reusable workflow calls (`jobs.<id>.uses`). Actions executed inside these workflows are locked to commit SHAs via this repository's `.github/workflows/actions.lock`, and external `uses:` inside composite actions under `actions/` are pinned to 40-character commit SHAs with version comments.
- **Avoid `pull_request_target`**: Never call these workflows from `pull_request_target` or pass untrusted user inputs (such as `workflow_dispatch` inputs or PR titles/bodies) into `*-command` inputs.
- **Restrict release and sync triggers**: Only call `goreleaser-release.yml`, `goreleaser-mise-release.yml`, `rust-release.yml`, `rust-mise-release.yml`, and `helm-chart-release.yml` from protected branch pushes (`main`) or release tag pushes (`v*`), call `sync-generated-pr.yml` only from `schedule` or `workflow_dispatch` on the default branch, and pass the `environment` input when enforcing GitHub Deployment Environment protection rules.
- **Pin tool versions**: Default external tool versions (`goreleaser-version`, `helm-version`, `cargo-audit-version`, `extension-version`) are pinned to concrete versions; avoid overriding them with floating tags such as `latest` in release workflows.

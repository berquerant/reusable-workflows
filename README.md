# reusable-workflows

Shared GitHub Actions reusable workflows for `berquerant` repositories.

See [docs/README.md](docs/README.md) for available workflows and usage.

## Local Development

Install linters (`actionlint`, `ghalint`) with [mise](https://mise.jdx.dev/) and run them (`zizmor` runs in CI via `zizmorcore/zizmor-action`):

```bash
mise install
mise run lint
```

## Smoke Tests

[`smoke-test.yml`](.github/workflows/smoke-test.yml) runs on every push and pull request to `main`. It calls the Go, Rust, Python CI, and `verify-release-tag` workflows against minimal fixtures in [`tests/fixtures/`](tests/fixtures) and exercises the `actions/shellcheck` and `actions/verify-release-tag` (positive and negative cases) composite actions to verify that they actually run. `helm-chart-*`, release workflows, `sync-generated-pr`, `emacs-ci`, `go-mise-ci`, `rust-mise-ci`, and composite actions that call external actions (`actions/setup-go`, `actions/setup-rust`, `actions/setup-buildx`) are not covered (`actions-lock-verify` and `rust-release` parity checks are exercised in [`ci.yml`](.github/workflows/ci.yml), which also runs on a daily schedule). See `AGENTS.md` for maintenance rules.

## Versioning of Examples

Usage examples in `docs/` are unified to the latest release tag. Check the [releases](https://github.com/berquerant/reusable-workflows/releases) page for the newest tag. See `AGENTS.md` for the maintenance rule.

## Release

Run the release task from a clean, up-to-date `main` branch (`mise run release` runs `lint` automatically; use `--dry-run` to preview changes):

```bash
mise run release -- --dry-run v0.10.3
mise run release v0.10.3
```

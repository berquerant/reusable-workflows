# `goreleaser-mise-release.yml`

Runs GoReleaser v2 to build and publish GitHub Releases using `jdx/mise-action` and optional pre-release checks.

For repositories that do not allow `jdx/mise-action` and use `actions/setup-go` directly, use [`goreleaser-release.yml`](goreleaser-release.md).

## Usage

```yaml
jobs:
  release:
    permissions:
      contents: write # create GitHub releases and upload release assets
    uses: berquerant/reusable-workflows/.github/workflows/goreleaser-mise-release.yml@v0.17.0
    with:
      pre-release-command: mise run
      version-package: github.com/berquerant/example/version
```

## Inputs

| Input | Type | Required | Default | Description |
| :--- | :--- | :---: | :--- | :--- |
| `pre-release-command` | `string` | no | `""` | Optional shell command to run before GoReleaser |
| `mise-install-args` | `string` | no | `go` | Arguments passed to `jdx/mise-action` `install_args` in the `release` job (defaults to `go` so unrelated tools are skipped) |
| `version-package` | `string` | no | `""` | Optional `VERSION_PACKAGE` environment variable for GoReleaser |
| `goreleaser-version` | `string` | no | `v2.20.5` | Pinned GoReleaser version to install |
| `goreleaser-args` | `string` | no | `release --clean` | Arguments passed to GoReleaser |
| `environment` | `string` | no | `""` | Optional GitHub Deployment Environment name for release protection rules |
| `timeout-minutes` | `number` | no | `15` | Job timeout in minutes |

## Environment Variables Set

- `REVISION`: Short Git commit SHA (`git rev-parse --short HEAD`)
- `VERSION`: Exact Git tag at `HEAD` when present (`git describe --tags --abbrev=0 --exact-match`)
- `VERSION_PACKAGE`: Set when `inputs.version-package` is non-empty

## Security

`pre-release-command` runs in a separate `pre-release` job with `contents: read` only (no write credentials); the `release` job (`contents: write`) only runs when `pre-release` succeeds or is skipped, and passes `mise-install-args` (default `go`) to skip installing unrelated tools. Pass only trusted, static values, and call this workflow only from protected branches or release tags.

## Permissions

Requires `contents: write` on the caller job.

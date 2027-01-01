# `helm-chart-release.yml`

Packages and releases Helm charts via `helm/chart-releaser-action` and pushes new chart versions to an OCI registry (default: GHCR).

## Usage

```yaml
jobs:
  release:
    permissions:
      contents: write
      packages: write
    uses: berquerant/reusable-workflows/.github/workflows/helm-chart-release.yml@v0.17.0
```

## Inputs

| Input | Type | Required | Default | Description |
| :--- | :--- | :---: | :--- | :--- |
| `helm-version` | `string` | no | `v4.3.3` | Pinned Helm version to install via `azure/setup-helm` |
| `oci-registry` | `string` | no | `""` | OCI registry URL (defaults to `oci://ghcr.io/<owner>/<repo>/charts`) |
| `environment` | `string` | no | `""` | Optional GitHub Deployment Environment name for release protection rules |
| `timeout-minutes` | `number` | no | `10` | Job timeout in minutes |

## Security

- Privilege separation: the `release` job holds `contents: write` only (for `chart-releaser`), stages non-symlink `*.tgz` packages, and passes them via artifact to the checkout-free `push-oci` job, which holds `packages: write` only.
- `oci-registry` trailing slashes are stripped and validated to match `oci://ghcr.io/<path>` (no `..`). Existing chart detection uses `helm show chart --version` and only pushes on explicit not-found errors.
- Call this workflow only from protected branches (`main`) or release tags (`v*`).

## Notes

- The workflow only logs in to `ghcr.io` using `GITHUB_TOKEN`. Custom `oci-registry` values must target GHCR paths accessible with that token.

## Permissions

Requires `contents: write` and `packages: write` on the caller job.

# `helm-chart-release.yml`

Packages and releases Helm charts via `helm/chart-releaser-action` and pushes new chart versions to an OCI registry (default: GHCR).

## Usage

```yaml
jobs:
  release:
    permissions:
      contents: write
      packages: write
    uses: berquerant/reusable-workflows/.github/workflows/helm-chart-release.yml@v0.11.0
```

## Inputs

| Input | Type | Required | Default | Description |
| :--- | :--- | :---: | :--- | :--- |
| `helm-version` | `string` | no | `v4.3.3` | Pinned Helm version to install via `azure/setup-helm` |
| `oci-registry` | `string` | no | `""` | OCI registry URL (defaults to `oci://ghcr.io/<owner>/<repo>/charts`) |
| `environment` | `string` | no | `""` | Optional GitHub Deployment Environment name for release protection rules |
| `timeout-minutes` | `number` | no | `10` | Job timeout in minutes |

## Security

This workflow holds `contents: write` and `packages: write`. Call it only from protected branches (`main`) or release tags (`v*`).

## Notes

- The workflow only logs in to `ghcr.io` using `GITHUB_TOKEN`. Custom `oci-registry` values must target GHCR paths accessible with that token.

## Permissions

Requires `contents: write` and `packages: write` on the caller job.

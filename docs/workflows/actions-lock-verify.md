# `actions-lock-verify.yml`

Verifies `.github/workflows/actions.lock` with `gh actions-lock --verify`.

## Usage

```yaml
jobs:
  actions-lock-verify:
    permissions:
      contents: read
    uses: berquerant/reusable-workflows/.github/workflows/actions-lock-verify.yml@v0.12.0
```

## Inputs

| Input | Type | Required | Default | Description |
| :--- | :--- | :---: | :--- | :--- |
| `timeout-minutes` | `number` | no | `5` | Job timeout in minutes |
| `working-directory` | `string` | no | `"."` | Working directory containing `.github/workflows/actions.lock` |
| `extension-version` | `string` | no | `"v0.5.1"` | Pinned version tag of `github/gh-actions-lock` |

## Permissions

Requires `contents: read` on the caller job.

## Required Status Checks

Register `<caller-job-id> / Verify actions.lock` (e.g. `actions-lock-verify / Verify actions.lock`) in repository rulesets.

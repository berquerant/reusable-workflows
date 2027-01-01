# `actions-lock-verify.yml`

Verifies `.github/workflows/actions.lock` with `gh actions-lock --verify`.

## Usage

```yaml
jobs:
  actions-lock-verify:
    permissions:
      contents: read
    uses: berquerant/reusable-workflows/.github/workflows/actions-lock-verify.yml@v0.17.0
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

## Security

- `extension-version` is installed via `gh extension install github/gh-actions-lock --pin "$EXTENSION_VERSION"` using a concrete default tag (`v0.5.1`). Pass only trusted, static values and avoid floating tags.
- GitHub Actions resolves action references in `.github/workflows/*.yml` to the commit SHAs recorded in `.github/workflows/actions.lock` at runtime; pair `actions-lock-verify` with scheduled runs (as in this repository's `ci.yml`) to detect lockfile drift promptly. Note that `actions.lock` does not cover reusable workflow calls (`jobs.<id>.uses`), so callers should pin reusable workflows to a tag or full commit SHA.

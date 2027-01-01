# `verify-release-tag.yml`

Verifies that a release tag matches a SemVer regex and points to a commit reachable from `origin/<target-branch>`.

Useful when repository rulesets split tag protection into `versions-creation` (limited bypass for creation) and `versions-immutable` (no bypass for `update`/`deletion`/`non_fast_forward`), and `tag_name_pattern` is unavailable (non-Enterprise plans).

## Usage

```yaml
jobs:
  verify-tag:
    permissions:
      contents: read
    uses: berquerant/reusable-workflows/.github/workflows/verify-release-tag.yml@v0.17.0

  release:
    needs:
      - verify-tag
    # ...
```

## Inputs

| Input | Type | Required | Default | Description |
| :--- | :--- | :---: | :--- | :--- |
| `tag-name` | `string` | no | `""` | Tag name to validate (defaults to `GITHUB_REF_NAME` when empty) |
| `target-sha` | `string` | no | `""` | Commit SHA or ref to check for ancestry (defaults to `GITHUB_SHA` when empty) |
| `target-branch` | `string` | no | `"main"` | Target branch on `origin` whose history must contain `target-sha` |
| `semver-regex` | `string` | no | `^v(0\|[1-9][0-9]*)\.(0\|[1-9][0-9]*)\.(0\|[1-9][0-9]*)(-[0-9A-Za-z-]+(\.[0-9A-Za-z-]+)*)?$` | Bash extended regex that `tag-name` must match |
| `timeout-minutes` | `number` | no | `5` | Job timeout in minutes |

## Permissions

Requires `contents: read` on the caller job.

## Security Notes

- Pass a full commit SHA (preferred for supply-chain pinning) when calling from release workflows.
- The reusable workflow checks out with `fetch-depth: 0` and `persist-credentials: false`, passes all inputs via `env:` to avoid expression injection, rejects empty or invalid `semver-regex` values, rejects `..` / leading `-` or `/` / control characters in `target-branch` and `target-sha`, and terminates git options with `--end-of-options` / `--`.

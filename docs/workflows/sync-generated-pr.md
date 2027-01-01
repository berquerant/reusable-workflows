# `sync-generated-pr.yml`

Scans eligible open bot PRs (or a single specified PR), regenerates derived files (such as `NOTICE` or Helm golden snapshots) in an isolated read-only job, and commits updates back to each PR branch in a separate write-only job.

## Usage

### Go (`make NOTICE`)

```yaml
name: Sync NOTICE

permissions: {}

on:
  schedule:
    - cron: "0 3 * * *"
  workflow_dispatch:
    inputs:
      pr-number:
        description: Optional PR number to sync
        type: string
        default: ""

concurrency:
  group: ${{ github.workflow }}
  cancel-in-progress: false

jobs:
  sync:
    permissions:
      contents: read # checkout repository; pushes use the GitHub App token
      pull-requests: read # discover open bot PRs and inspect changed files
    uses: berquerant/reusable-workflows/.github/workflows/sync-generated-pr.yml@v0.17.0 # prefer a full 40-char commit SHA in production when passing app-private-key
    with:
      setup: go
      generate-command: make NOTICE
      allowed-source-paths: |
        go.mod
        go.sum
      generated-paths: |
        NOTICE
      pr-number: ${{ inputs.pr-number }}
      app-client-id: ${{ vars.SYNC_APP_CLIENT_ID }}
    secrets:
      app-private-key: ${{ secrets.SYNC_APP_PRIVATE_KEY }}
```

### Go with mise (`mise run notice`)

```yaml
    with:
      setup: mise
      generate-command: mise run notice
      allowed-source-paths: |
        go.mod
        go.sum
      generated-paths: |
        NOTICE
```

### Helm golden snapshots (`make golden`)

```yaml
    with:
      setup: helm
      generate-command: make golden
      allowed-source-paths: |
        charts/fluent-sandbox/values.yaml
      generated-paths: |
        tests/fluent-sandbox/golden
```

## Inputs

| Input | Type | Required | Default | Description |
| :--- | :--- | :---: | :--- | :--- |
| `setup` | `string` | no | `none` | Toolchain to set up before running `generate-command` (`none`, `go`, `mise`, `helm`) |
| `generate-command` | `string` | yes | — | Shell command that regenerates derived files |
| `allowed-source-paths` | `string` | yes | — | Newline-separated file paths or directory prefixes allowed as source changes in eligible PRs |
| `generated-paths` | `string` | yes | — | Newline-separated file paths or directory prefixes allowed to be committed |
| `allowed-actors` | `string` | no | `renovate[bot]`<br>`dependabot[bot]` | Newline-separated PR author logins eligible for automatic syncing |
| `base-branch` | `string` | no | `""` | Target base branch for eligible PRs (defaults to the repository default branch) |
| `pr-number` | `string` | no | `""` | Optional single PR number to inspect instead of scanning all open PRs |
| `working-directory` | `string` | no | `.` | Working directory for `generate-command` (and `go mod download` when `setup` is `go`) |
| `go-version-file` | `string` | no | `go.mod` | Path to `go.mod` relative to repository root (when `setup` is `go`) |
| `helm-version` | `string` | no | `v4.3.3` | Pinned Helm version to install via `azure/setup-helm` (when `setup` is `helm`) |
| `environment` | `string` | no | `""` | Optional GitHub Deployment Environment name for `commit` job protection rules |
| `commit-message` | `string` | no | `chore: update generated files` | Commit message for generated file updates |
| `commit-author-name` | `string` | no | `""` | Optional git author/committer name override |
| `commit-author-email` | `string` | no | `""` | Optional git author/committer email override |
| `app-client-id` | `string` | yes | — | GitHub App Client ID for minting a short-lived installation token |
| `timeout-minutes` | `number` | no | `10` | Job timeout in minutes |

## Secrets

| Secret | Required | Description |
| :--- | :---: | :--- |
| `app-private-key` | yes | GitHub App private key paired with `app-client-id` |

## Security

- **Trigger from trusted events only**: Call this workflow only from `schedule` and `workflow_dispatch` on the default branch. Never call it from `pull_request_target`.
- **Pin caller references by commit SHA**: Because `gh actions-lock` does not lock reusable workflow calls (`uses: owner/repo/.github/workflows/...@ref`), pin callers that pass `app-private-key` to a full 40-character commit SHA with a version comment (e.g. `@<sha> # <release-tag>`).
- **Base branch restriction**: `discover` only selects open, non-draft, same-repository PRs targeting `base-branch` (defaulting to the repository default branch, failing closed if empty) authored by `allowed-actors`.
- **Privilege separation & cache isolation**: `generate` runs with `contents: read` only, disables Actions caching (`cache: false` on `actions/setup-go` and `jdx/mise-action`, with `check-latest: false` on `actions/setup-go`) so untrusted PR code cannot poison default-branch caches, uploads only the single patch file, and has no access to write tokens or `app-private-key`. `discover` uploads a sentinel artifact (`generated-patch-pr-sentinel`) so `actions/download-artifact@v8` always extracts each PR artifact into its own isolated `generated-patch-pr-<num>/` subdirectory even when only one PR produces a patch. `commit` never executes repository scripts or build tools; it obtains target PR branches and SHAs exclusively from `discover` outputs (never from the `generate` artifact), verifies each PR artifact directory contains strictly one regular non-symlink `patch-pr-<num>.diff`, masks the Base64-encoded GitHub App authorization token with `::add-mask::`, and scopes `GIT_CONFIG_*` credentials exclusively to `git fetch` and `git push`.
- **Strict path and file-mode allowlisting**: PRs touching any file outside `allowed-source-paths` and `generated-paths` (or touching `.git/` or `.github/`) are skipped. `commit` rejects rename/copy headers and allowlists only regular file modes (`100644`/`100755`, rejecting symlinks `120000`, gitlinks `160000`, and other modes) in pre-apply patch headers, re-verifies every staged index entry (`000000`/`100644`/`100755` modes and exact path) via `git diff --cached --raw -z --no-renames` before committing, and verifies the PR branch HEAD still matches the discovered SHA.
- **Deployment environment protection rules (`environment`)**: Passing `environment` applies GitHub Deployment Environment protection rules (such as restricting `commit` execution to the default branch or requiring reviewers). Note that when passing secrets explicitly (`app-private-key: ${{ secrets.SYNC_APP_PRIVATE_KEY }}`), GitHub Actions cannot read Environment Secrets because caller jobs cannot specify `environment:`; keep `SYNC_APP_PRIVATE_KEY` as a repository or organization secret rather than switching to `secrets: inherit`.
- **GitHub App token & rulesets (required)**: This workflow requires `app-client-id` and `app-private-key` (no `GITHUB_TOKEN` push fallback) so every push uses a short-lived installation token and re-triggers `pull_request` CI checks. Grant the GitHub App only `Contents: Read and write` (plus required `Metadata: Read-only`) on the target repository—never grant `Workflows` permission. Protect the default branch and release tags (e.g. `v*`) with repository rulesets without adding the App to the bypass list so a compromised token cannot push to protected branches or trigger tag-based release workflows. The installation token is minted inside `commit` with `permission-contents: write` scoped to the current repository and automatically revoked in the post-step.

## Notes

- When `setup: mise` is used, `jdx/mise-action` runs at the repository root regardless of `working-directory`; keep the `mise` configuration (`mise.toml` / `.mise.toml`) at the repository root.
- When `setup: go` is used, `go-version-file` is resolved relative to the **repository root**, whereas `working-directory` applies to `go mod download` and `generate-command`.
- Prefer the minimal `setup` toolchain needed by `generate-command` (for example, `setup: go` instead of `setup: mise` when generation only requires Go tools) and restrict `allowed-actors` to only the bot(s) actually used in the repository.

## Renovate Configuration (`gitIgnoredAuthors`)

Renovate treats PR branches with external commits as manually modified and stops rebasing them unless the commit author email is listed in `gitIgnoredAuthors`. Add the GitHub App bot email to your shared Renovate config:

```json
{
  "gitIgnoredAuthors": [
    "<bot-user-id>+<app-slug>[bot]@users.noreply.github.com"
  ]
}
```

## Permissions

Requires `pull-requests: read` and `contents: read` on the caller job. Pushes are performed solely with the short-lived GitHub App installation token (`app-client-id` and `app-private-key`).

## Required Status Checks

This workflow includes a `summary` job named `Sync Generated PR` that aggregates `discover`, `generate`, and `commit`.

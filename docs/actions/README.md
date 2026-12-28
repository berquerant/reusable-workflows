# Composite Actions

Callers should pin action references to a release tag (e.g. `@v0.12.0`) or full commit SHA.

## `actions/setup-go`

Sets up Go with `actions/setup-go` and runs `go mod download`.

```yaml
- uses: berquerant/reusable-workflows/actions/setup-go@v0.12.0
```

| Input | Required | Default | Description |
| :--- | :---: | :--- | :--- |
| `go-version-file` | no | `go.mod` | Path to `go.mod` relative to repository root |
| `cache-dependency-path` | no | `go.sum` | Path to `go.sum` relative to repository root |
| `cache` | no | `"true"` | Whether to cache Go modules and build cache |
| `working-directory` | no | `.` | Working directory containing `go.mod` |

## `actions/setup-rust`

Sets up the Rust toolchain via `rustup` and caches Cargo artifacts with `Swatinem/rust-cache`.

```yaml
- uses: berquerant/reusable-workflows/actions/setup-rust@v0.12.0
```

| Input | Required | Default | Description |
| :--- | :---: | :--- | :--- |
| `toolchain` | no | `stable` | Rust toolchain to install via `rustup` |
| `components` | no | `clippy rustfmt` | Space-separated `rustup` components to install |
| `workspaces` | no | `.` | Workspaces path passed to `Swatinem/rust-cache` |

## `actions/shellcheck`

Registers `shellcheck-matcher.json` and runs `shellcheck -f gcc` on tracked `*.sh` files (or specified `files`).

```yaml
- uses: berquerant/reusable-workflows/actions/shellcheck@v0.12.0
```

| Input | Required | Default | Description |
| :--- | :---: | :--- | :--- |
| `files` | no | `""` | Space-separated file paths to check (auto-discovers tracked `*.sh` files when empty) |
| `exclude` | no | `""` | Comma-separated ShellCheck error codes to exclude |

## `actions/setup-buildx`

Sets up Docker Buildx with configurable `buildkitd-config-inline` (defaults to `mirror.gcr.io` mirror for `docker.io`).

```yaml
- uses: berquerant/reusable-workflows/actions/setup-buildx@v0.12.0
```

| Input | Required | Default | Description |
| :--- | :---: | :--- | :--- |
| `buildkitd-config-inline` | no | `[registry."docker.io"]\n  mirrors = ["mirror.gcr.io"]` | Inline BuildKit daemon configuration |

## `actions/verify-release-tag`

Verifies that a release tag matches a SemVer regex and points to a commit reachable from `origin/<target-branch>`.
Requires a prior `actions/checkout` step with `fetch-depth: 0`.

```yaml
- uses: berquerant/reusable-workflows/actions/verify-release-tag@v0.12.0
```

| Input | Required | Default | Description |
| :--- | :---: | :--- | :--- |
| `tag-name` | no | `""` | Tag name to validate (defaults to `GITHUB_REF_NAME` when empty) |
| `target-sha` | no | `""` | Commit SHA or ref to check for ancestry (defaults to `GITHUB_SHA` when empty) |
| `target-branch` | no | `main` | Target branch on `origin` whose history must contain `target-sha` |
| `semver-regex` | no | `^v(0\|[1-9][0-9]*)\.(0\|[1-9][0-9]*)\.(0\|[1-9][0-9]*)(-[0-9A-Za-z-]+(\.[0-9A-Za-z-]+)*)?$` | Bash extended regex that `tag-name` must match |

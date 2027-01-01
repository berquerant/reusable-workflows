# `rust-mise-release.yml`

Builds Rust release binaries across configurable `os` and `arch` targets using `jdx/mise-action`, packages flat `.tar.gz` archives with SHA-256 `checksums.txt`, and publishes a GitHub Release via `gh release create`.

For repositories that do not allow `jdx/mise-action` and install Rust via `rustup` directly, use [`rust-release.yml`](rust-release.md).

## Usage

```yaml
jobs:
  release:
    permissions:
      contents: write # create GitHub releases and upload release assets
    uses: berquerant/reusable-workflows/.github/workflows/rust-mise-release.yml@v0.17.0
    with:
      os: "darwin"
      arch: "arm64"
```

## Inputs

| Input | Type | Required | Default | Description |
| :--- | :--- | :---: | :--- | :--- |
| `os` | `string` | no | `linux darwin` | Comma-, space-, or newline-separated target OS list (`linux`, `darwin`/`macos`) |
| `arch` | `string` | no | `amd64 arm64` | Comma-, space-, or newline-separated target architecture list (`amd64`/`x86_64`, `arm64`/`aarch64`) |
| `exclude` | `string` | no | `""` | Optional comma-, space-, or newline-separated `os/arch` pairs to exclude (e.g. `darwin/amd64`) |
| `binary-name` | `string` | no | `""` | Binary target name to build (auto-detected when the workspace has a single binary) |
| `working-directory` | `string` | no | `.` | Working directory containing `Cargo.toml` |
| `mise-install-args` | `string` | no | `rust` | Arguments passed to `jdx/mise-action` `install_args` (defaults to `rust` so non-Rust tools are skipped) |
| `linux-libc` | `string` | no | `musl` | Linux C library target (`musl` or `gnu`) |
| `macos-runner` | `string` | no | `macos-latest` | GitHub-hosted macOS runner label for `darwin` builds (`macos-latest`, `macos-26`, or `macos-15`) |
| `include-files` | `string` | no | `LICENSE README.md` | Relative files under `working-directory` to include in each archive if present |
| `verify-version` | `boolean` | no | `true` | Verify `Cargo.toml` package version matches `tag-name` (leading `v` stripped) |
| `tag-name` | `string` | no | `""` | Release tag name (defaults to `GITHUB_REF_NAME` when empty) |
| `generate-notes` | `boolean` | no | `true` | Pass `--generate-notes` to `gh release create` |
| `draft` | `boolean` | no | `false` | Create the GitHub Release as a draft |
| `prerelease` | `string` | no | `auto` | Prerelease mode (`auto` marks tags containing `-`, `true`, or `false`) |
| `dry-run` | `boolean` | no | `false` | Build archives and `checksums.txt` without creating the GitHub Release |
| `submodules` | `boolean` | no | `false` | Whether to checkout git submodules |
| `environment` | `string` | no | `""` | Optional GitHub Deployment Environment name for release protection rules |
| `timeout-minutes` | `number` | no | `20` | Build job timeout in minutes |

## Target Matrix

| Normalized `os` | Normalized `arch` | Runner | Rust target triple |
| :--- | :--- | :--- | :--- |
| `linux` | `amd64` | `ubuntu-24.04` | `x86_64-unknown-linux-<linux-libc>` |
| `linux` | `arm64` | `ubuntu-24.04-arm` | `aarch64-unknown-linux-<linux-libc>` |
| `darwin` | `amd64` | `<macos-runner>` (default `macos-latest`, cross-compiled) | `x86_64-apple-darwin` |
| `darwin` | `arm64` | `<macos-runner>` (default `macos-latest`) | `aarch64-apple-darwin` |

## Release Assets

- `<binary>_<version>_<os>_<arch>.tar.gz` — flat archive containing the binary and any existing files listed in `include-files`
- `checksums.txt` — sorted SHA-256 checksums for all `.tar.gz` archives

## Notes

- `jdx/mise-action` runs at the repository root, so keep `mise.toml` / `.mise.toml` at the repository root.
- `mise-install-args` defaults to `rust` so release builds skip installing unrelated tools (e.g. `node`, linters). Override it (or set it to `""`) if your build requires additional `mise`-managed tools.

## Permissions

Requires `contents: write` on the caller job (the `build` job runs with `contents: read`; only the `release` job holds `contents: write` and does not check out the repository).

## Security

- Uses the pre-installed first-party GitHub CLI (`gh release create --verify-tag`) instead of third-party release actions.
- Builds run with `contents: read`, `cache: false`, and `--locked`; only the checkout-free `release` job holds `contents: write`.
- Before publishing, `prepare` uploads a sentinel artifact (`release-asset-sentinel`) so `actions/download-artifact@v8` always extracts each target into its own isolated `release-asset-<os>-<arch>/` subdirectory even for single-target builds. The `release` job copies strictly one validated regular archive per target into `release-staging`, verifies the target set and binary/version prefix (no symlinks or extra files), and resolves annotated tag chains (up to 10 hops) to verify the remote tag points to `github.sha` (anti-TOCTOU).
- `include-files` rejects symlinks, files resolving outside `working-directory`, and basenames failing `^[A-Za-z0-9][A-Za-z0-9._-]*$`; `tar` terminates options with `--` and strips runner ownership metadata (`--owner=0 --group=0 --numeric-owner` on Linux; `--uid 0 --gid 0 --uname "" --gname ""` and `COPYFILE_DISABLE=1` on macOS).
- Pass only trusted, static values for all inputs (`os`, `arch`, `exclude`, `binary-name`, `working-directory`, `mise-install-args`, `macos-runner`, `include-files`, `tag-name`).
- Note that `dry-run: true` skips `gh release create` but the `release` job still receives `contents: write` because GitHub Actions cannot make job `permissions:` conditional on inputs.
- Call this workflow only from protected release tag pushes (`v*`) so `github.sha` matches the tagged commit, and pass the `environment` input when enforcing GitHub Deployment Environment protection rules.

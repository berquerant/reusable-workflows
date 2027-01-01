# AGENTS.md

## Versioning

- Start at `v0.1.0` (breaking changes may occur before `v1.0.0`).
- Callers should pin to a specific version tag (e.g. `@v0.1.0`) or commit SHA.

## Design Conventions

- **Least-privilege permissions**: Declare top-level `permissions: {}` and grant only the minimum required permissions per job, documenting the purpose of each permission with an inline YAML comment.
- **Inline rationale comments**: Add inline YAML comments explaining notable non-default settings (e.g. `fetch-depth: 0`, `cache: false`).
- **Checkout safety**: Set `persist-credentials: false` on `actions/checkout`.
- **Timeouts**: Set explicit `timeout-minutes` on every job.
- **Concurrency**: Managed at the caller workflow's top level.
- **Supply-chain integrity**: Keep `uses:` references in `.github/workflows/*.yml` as full semver tags consistent with `.github/workflows/actions.lock` (via `gh actions-lock`; GitHub Actions resolves locked commit SHAs from `actions.lock` at runtime), and verify `.github/workflows/actions.lock` in CI (`gh actions-lock --verify`, including `ci.yml`'s daily `schedule`). Keep external `uses:` references in composite actions under `actions/` pinned to 40-character commit SHAs with version comments.
- **Linting**: Run `mise run lint` (`actionlint`, `ghalint`) before committing workflow changes (`zizmor` and `rust-release` parity checks run in CI).
- **Documentation**: Document each workflow in `docs/workflows/<name>.md` and add an entry to `docs/README.md`.
- **Cross-repository edits**: When updating another repository to call workflows from this repository, create a git worktree under `.git-worktree/` inside this repository.

## Documentation Version References

- Usage examples in `docs/workflows/<name>.md`, `docs/actions/README.md`, and `docs/README.md` must always be unified to the **latest release tag**.
- Releases are performed via `mise run release <tag>` ([`scripts/release.sh`](scripts/release.sh)), which updates all documentation example tags to `<tag>`, commits, pushes to `origin/main`, and creates and pushes tag `<tag>`. Use `mise run release -- --dry-run <tag>` to preview before pushing.

## Composite Actions

- Reusable workflows in this repository do **not** call the composite actions under `actions/`. Inside a reusable workflow, a local reference (`uses: ./actions/...`) resolves against the **caller's** workspace, not this repository. An external reference (`berquerant/reusable-workflows/actions/...@<tag>`) would require the tag to exist before the workflow that uses it is released.
- Setup steps (Go, Rust, etc.) are therefore implemented inline in each workflow. Duplication between workflows (e.g. `prepare` matrix generation, `summary` result checks) is accepted for this reason; when changing one, check its siblings.
- Composite actions are provided for callers to use directly. Keep their `uses:` references pinned to a commit SHA with a version comment.

## Tool Version Policy

- Default external tool versions (`helm-version`, `goreleaser-version`, `cargo-audit-version`, `extension-version`) are pinned to concrete release versions for supply-chain safety and reproducibility. Callers may still override these inputs explicitly when needed.
- `rust-ci.yml` and `rust-mise-ci.yml` cache `cargo-audit` under the key `<os>-cargo-audit-<cargo-audit-version>`, so bumping `cargo-audit-version` automatically refreshes the cached binary.
- Document pinned default versions in each workflow's doc page.

## Smoke Tests

- `.github/workflows/smoke-test.yml` calls the reusable workflows against minimal fixtures under `tests/fixtures/` to catch runtime errors (input wiring, matrix generation, summary logic) that linters cannot.
- When adding or changing a CI-type reusable workflow, add or update the matching job in `smoke-test.yml` and, if needed, a fixture. Fixtures must be self-contained (commit lockfiles such as `Cargo.lock` and `uv.lock`).
- Not covered: `helm-chart-*` (need a `kind` cluster), release workflows and `sync-generated-pr` (side effects), `emacs-ci` (no `working-directory` input; it expects files at the repository root), `go-mise-ci`, `rust-mise-ci`, and composite actions with external `uses:` (`actions/setup-go`, `actions/setup-rust`, `actions/setup-buildx`; `gh actions-lock` cannot lock transitive dependencies under `./actions/...` and `actionlint` 1.7.12 does not yet accept `$/actions/...`).
- After adding or removing a workflow file, run `gh actions-lock` and commit `.github/workflows/actions.lock`; otherwise `actions-lock-verify` fails.

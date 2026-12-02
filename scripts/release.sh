#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: scripts/release.sh [--dry-run] <tag>

Update example tags in docs/ to <tag>, commit, push to origin/main,
and create and push lightweight tag <tag>.

Options:
  -n, --dry-run  Run pre-flight checks and preview doc changes without modifying git state
  -h, --help     Show this help message
EOF
}

dry_run=false
tag=""

while [ "$#" -gt 0 ]; do
  case "$1" in
    -n|--dry-run)
      dry_run=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      echo "Error: unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
    *)
      if [ -n "$tag" ]; then
        echo "Error: unexpected argument: $1" >&2
        usage >&2
        exit 1
      fi
      tag="$1"
      shift
      ;;
  esac
done

if [ -z "$tag" ]; then
  echo "Error: <tag> is required" >&2
  usage >&2
  exit 1
fi

if ! [[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Error: tag must match vX.Y.Z (got: $tag)" >&2
  exit 1
fi

repo_root="$(git rev-parse --show-toplevel)"
cd "$repo_root"

current_branch="$(git branch --show-current)"
if [ "$current_branch" != "main" ]; then
  echo "Error: releases must be run from 'main' branch (current: ${current_branch:-detached})" >&2
  exit 1
fi

if [ -n "$(git status --short)" ]; then
  echo "Error: working tree is not clean; commit or stash changes first" >&2
  exit 1
fi

if git rev-parse -q --verify "refs/tags/${tag}" >/dev/null; then
  echo "Error: tag '${tag}' already exists locally" >&2
  exit 1
fi

if [ -n "$(git ls-remote --tags origin "refs/tags/${tag}")" ]; then
  echo "Error: tag '${tag}' already exists on origin" >&2
  exit 1
fi

git fetch origin main --quiet
behind_count="$(git rev-list --count HEAD..origin/main)"
if [ "$behind_count" -gt 0 ]; then
  echo "Error: local main is ${behind_count} commit(s) behind origin/main; pull or rebase first" >&2
  exit 1
fi

echo "Running mise run lint..."
mise run lint

shopt -s nullglob
doc_files=(
  docs/README.md
  docs/actions/README.md
  docs/workflows/*.md
)
shopt -u nullglob

changed_files=()
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

for file in "${doc_files[@]}"; do
  [ -f "$file" ] || continue
  tmp_file="$(mktemp "${tmp_dir}/release.XXXXXX")"
  TAG="$tag" perl -pe 's{(berquerant/reusable-workflows/[^@\s]+|\(e\.g\. `)\@v[0-9]+\.[0-9]+\.[0-9]+}{$1\@$ENV{TAG}}g' "$file" > "$tmp_file"
  if ! cmp -s "$file" "$tmp_file"; then
    changed_files+=("$file")
    if [ "$dry_run" = true ]; then
      diff -u --label "a/${file}" --label "b/${file}" "$file" "$tmp_file" || true
    else
      mv "$tmp_file" "$file"
    fi
  fi
done

if [ "${#changed_files[@]}" -gt 0 ]; then
  if [ "$dry_run" = true ]; then
    echo "[dry-run] Would stage ${#changed_files[@]} file(s) and commit: docs: update example tags to ${tag}"
  else
    git add "${changed_files[@]}"
    git commit -m "docs: update example tags to ${tag}"
  fi
else
  echo "No documentation tag changes needed."
fi

if [ "$dry_run" = true ]; then
  echo "[dry-run] Would run: git push origin main"
  echo "[dry-run] Would run: git tag ${tag}"
  echo "[dry-run] Would run: git push origin ${tag}"
  exit 0
fi

git push origin main
git tag "$tag"
git push origin "$tag"

echo "Released ${tag}."

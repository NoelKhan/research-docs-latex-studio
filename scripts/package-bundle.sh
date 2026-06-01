#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/package-bundle.sh <bundle-path> [--venue <name>] [--label <name>]

Examples:
  ./scripts/package-bundle.sh bundles/submissions/my-bundle
  ./scripts/package-bundle.sh bundles/revisions/my-bundle
EOF
}

if [[ $# -lt 1 ]]; then
  usage
  exit 1
fi

bundle_path="$1"
shift

venue=""
label=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --venue)
      venue="${2:-}"
      shift 2
      ;;
    --label)
      label="${2:-}"
      shift 2
      ;;
    *)
      echo "Unknown option: $1"
      usage
      exit 1
      ;;
  esac
done

if [[ ! -d "$bundle_path" ]]; then
  echo "Bundle directory does not exist: $bundle_path"
  exit 1
fi

bundle_name="$(basename "$bundle_path")"
parent_name="$(basename "$(dirname "$bundle_path")")"
out_dir="dist/bundles/${parent_name}"
mkdir -p "$out_dir"

if [[ -z "$venue" && "$parent_name" == "submissions" && -f "${bundle_path}/venue_metadata.md" ]]; then
  venue_line=$(rg -n -m1 '^- Venue:\s*' "${bundle_path}/venue_metadata.md" || true)
  if [[ -n "$venue_line" ]]; then
    venue="$(printf '%s' "$venue_line" | sed -E 's/^[0-9]+:- Venue:\s*//')"
  fi
fi

slugify() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//'
}

zip_base="$bundle_name"
if [[ -n "$venue" ]]; then
  zip_base="${zip_base}-$(slugify "$venue")"
fi
if [[ -n "$label" ]]; then
  zip_base="${zip_base}-$(slugify "$label")"
fi

zip_file="${out_dir}/${zip_base}.zip"
zip_abs="$(pwd)/${zip_file}"

# Create zip from parent directory so paths inside archive start at bundle folder.
(
  cd "$(dirname "$bundle_path")"
  zip -rq "$zip_abs" "$bundle_name"
)

echo "Created package: ${zip_file}"

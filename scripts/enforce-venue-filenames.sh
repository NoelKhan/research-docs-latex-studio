#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/enforce-venue-filenames.sh <bundle-path> --venue <ieee|acm|elsevier|springer>

Checks required files and naming policy for venue-ready submission bundles.
EOF
}

if [[ $# -lt 3 ]]; then
  usage
  exit 1
fi

bundle_path="$1"
shift

venue=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --venue)
      venue="${2:-}"
      shift 2
      ;;
    *)
      echo "Unknown option: $1"
      usage
      exit 1
      ;;
  esac
done

if [[ -z "$venue" ]]; then
  echo "--venue is required"
  exit 1
fi

if [[ ! -d "$bundle_path" ]]; then
  echo "Bundle directory does not exist: $bundle_path"
  exit 1
fi

case "$venue" in
  ieee|acm|elsevier|springer) ;;
  *)
    echo "Unsupported venue: $venue"
    exit 1
    ;;
esac

required=(
  "README.md"
  "manuscript.tex"
  "cover_letter.tex"
  "highlights.md"
  "graphical_abstract.md"
  "pre_submission_checklist.md"
  "venue_metadata.md"
  "venue_requirements.md"
  "submission_manifest.md"
  "assets"
)

missing=0
for item in "${required[@]}"; do
  if [[ ! -e "${bundle_path}/${item}" ]]; then
    echo "Missing required venue file: ${item}"
    missing=1
  fi
done

manifest="${bundle_path}/submission_manifest.md"
if [[ -f "$manifest" ]]; then
  if ! rg -q "^- Venue:\s*${venue}\s*$" "$manifest"; then
    echo "Manifest venue does not match expected venue '${venue}'."
    missing=1
  fi
fi

bundle_name="$(basename "$bundle_path")"
expected_zip="dist/bundles/submissions/${bundle_name}-${venue}.zip"
if [[ ! -f "$expected_zip" ]]; then
  echo "Expected venue zip not found yet: ${expected_zip}"
  echo "Run: ./scripts/package-bundle.sh ${bundle_path} --venue ${venue}"
  missing=1
fi

if [[ "$missing" -ne 0 ]]; then
  echo "Venue filename policy check failed: ${bundle_path}"
  exit 1
fi

echo "Venue filename policy check passed: ${bundle_path}"

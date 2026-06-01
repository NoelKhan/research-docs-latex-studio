#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/verify-bundle.sh <bundle-path> <bundle-type>

bundle-type:
  submission | revision

Examples:
  ./scripts/verify-bundle.sh bundles/submissions/my-bundle submission
  ./scripts/verify-bundle.sh bundles/revisions/my-bundle revision
EOF
}

if [[ $# -ne 2 ]]; then
  usage
  exit 1
fi

bundle_path="$1"
bundle_type="$2"

if [[ ! -d "$bundle_path" ]]; then
  echo "Bundle directory does not exist: $bundle_path"
  exit 1
fi

required=()
case "$bundle_type" in
  submission)
    required=(
      "README.md"
      "manuscript.tex"
      "cover_letter.tex"
      "highlights.md"
      "graphical_abstract.md"
      "pre_submission_checklist.md"
      "assets"
    )
    ;;
  revision)
    required=(
      "README.md"
      "revised_manuscript.tex"
      "response_to_reviewers.tex"
      "rebuttal_letter.tex"
      "revision_changelog.md"
      "camera_ready_checklist.md"
      "assets"
    )
    ;;
  *)
    echo "Unknown bundle type: $bundle_type"
    usage
    exit 1
    ;;
esac

missing=0
for item in "${required[@]}"; do
  if [[ ! -e "${bundle_path}/${item}" ]]; then
    echo "Missing required item: ${item}"
    missing=1
  fi
done

if [[ "$missing" -ne 0 ]]; then
  echo "Bundle verification failed."
  exit 1
fi

echo "Bundle verification passed: ${bundle_path}"

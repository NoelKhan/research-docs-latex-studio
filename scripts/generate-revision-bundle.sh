#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/generate-revision-bundle.sh <bundle-name> <profile> [--title "..."] [--author "..."] [--date "..."]

Example:
  ./scripts/generate-revision-bundle.sh neurips-r1 report --title "Reliable Agent Systems" --author "Noel Khan"
EOF
}

if [[ $# -lt 2 ]]; then
  usage
  exit 1
fi

bundle_name="$1"
profile="$2"
shift 2

extra_args=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --title|--author|--date)
      extra_args+=("$1" "${2:-}")
      shift 2
      ;;
    *)
      echo "Unknown option: $1"
      usage
      exit 1
      ;;
  esac
done

base_dir="bundles/revisions/${bundle_name}"
revised_path="${base_dir}/revised_manuscript.tex"

mkdir -p "$base_dir/assets"

./scripts/new-doc.sh "$profile" "__tmp_revision_${bundle_name}" "${extra_args[@]}"
cp "drafts/__tmp_revision_${bundle_name}.tex" "$revised_path"
rm -f "drafts/__tmp_revision_${bundle_name}.tex"

cp src/response_to_reviewers.tex "${base_dir}/response_to_reviewers.tex"
cp src/rebuttal_letter.tex "${base_dir}/rebuttal_letter.tex"
cp templates/revision_changelog.md "${base_dir}/revision_changelog.md"
cp checklists/camera_ready_checklist.md "${base_dir}/camera_ready_checklist.md"

cat > "${base_dir}/README.md" <<EOF
# Revision Bundle: ${bundle_name}

Generated profile: ${profile}

## Included Files

- revised_manuscript.tex
- response_to_reviewers.tex
- rebuttal_letter.tex
- revision_changelog.md
- camera_ready_checklist.md
- assets/ (updated figures and supplementary files)

## Suggested Next Steps

1. Fill point-by-point responses with section references.
2. Track all manuscript changes in revision_changelog.md.
3. Ensure revised manuscript, response, and rebuttal are consistent.
4. Run camera-ready checklist before final upload.
EOF

echo "Created revision bundle at: ${base_dir}"

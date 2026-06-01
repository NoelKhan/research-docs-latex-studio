#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/generate-submission-bundle.sh <bundle-name> <profile> [--title "..."] [--author "..."] [--date "..."]

Example:
  ./scripts/generate-submission-bundle.sh cvpr-initial ieee --title "Vision at Scale" --author "Noel Khan"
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

base_dir="bundles/submissions/${bundle_name}"
manuscript_path="${base_dir}/manuscript.tex"

mkdir -p "$base_dir/assets"

./scripts/new-doc.sh "$profile" "__tmp_submission_${bundle_name}" "${extra_args[@]}"
cp "drafts/__tmp_submission_${bundle_name}.tex" "$manuscript_path"
rm -f "drafts/__tmp_submission_${bundle_name}.tex"

cp src/cover_letter.tex "${base_dir}/cover_letter.tex"
cp templates/highlights.md "${base_dir}/highlights.md"
cp templates/graphical_abstract.md "${base_dir}/graphical_abstract.md"
cp checklists/pre_submission_checklist.md "${base_dir}/pre_submission_checklist.md"

cat > "${base_dir}/README.md" <<EOF
# Submission Bundle: ${bundle_name}

Generated profile: ${profile}

## Included Files

- manuscript.tex
- cover_letter.tex
- highlights.md
- graphical_abstract.md
- pre_submission_checklist.md
- assets/ (place figures, supplementary files, videos)

## Suggested Next Steps

1. Finalize manuscript content and references.
2. Tailor cover letter to the target venue/editor.
3. Fill highlights and graphical abstract notes.
4. Complete pre-submission checklist.
EOF

echo "Created submission bundle at: ${base_dir}"

#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/generate-submission-manifest.sh <bundle-path> --venue <name> [--track <name>] [--url <url>] [--deadline <date>] [--corresponding <name>] [--keywords <csv>]

Example:
  ./scripts/generate-submission-manifest.sh bundles/submissions/icml-2026 \
    --venue icml --track "Main Track" --url "https://openreview.net" --deadline "2026-01-10" \
    --corresponding "Noel Khan" --keywords "mlops,agents,reliability"
EOF
}

if [[ $# -lt 3 ]]; then
  usage
  exit 1
fi

bundle_path="$1"
shift

venue=""
track="TBD"
submission_url="TBD"
deadline="TBD"
corresponding="TBD"
keywords="TBD"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --venue)
      venue="${2:-}"
      shift 2
      ;;
    --track)
      track="${2:-}"
      shift 2
      ;;
    --url)
      submission_url="${2:-}"
      shift 2
      ;;
    --deadline)
      deadline="${2:-}"
      shift 2
      ;;
    --corresponding)
      corresponding="${2:-}"
      shift 2
      ;;
    --keywords)
      keywords="${2:-}"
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
  echo "Bundle path not found: $bundle_path"
  exit 1
fi

manifest_path="${bundle_path}/submission_manifest.md"

echo "# Submission Manifest" > "$manifest_path"
echo "" >> "$manifest_path"
echo "## Metadata" >> "$manifest_path"
echo "" >> "$manifest_path"
echo "- Venue: ${venue}" >> "$manifest_path"
echo "- Track/Journal: ${track}" >> "$manifest_path"
echo "- Submission URL: ${submission_url}" >> "$manifest_path"
echo "- Deadline: ${deadline}" >> "$manifest_path"
echo "- Corresponding author: ${corresponding}" >> "$manifest_path"
echo "- Keywords: ${keywords}" >> "$manifest_path"
echo "" >> "$manifest_path"
echo "## File Map" >> "$manifest_path"
echo "" >> "$manifest_path"

# List top-level files and directories in deterministic order.
while IFS= read -r item; do
  echo "- ${item}" >> "$manifest_path"
done < <(cd "$bundle_path" && find . -maxdepth 1 -mindepth 1 | sed 's#^./##' | sort)

echo "Created manifest: ${manifest_path}"

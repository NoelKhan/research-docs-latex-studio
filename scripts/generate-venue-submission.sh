#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/generate-venue-submission.sh <venue> <bundle-name> [--title "..."] [--author "..."] [--date "..."] [--track "..."] [--url "..."] [--deadline "..."] [--corresponding "..."] [--keywords "..."] [--notes "..."]

Supported venues:
  ieee, acm, elsevier, springer

Examples:
  ./scripts/generate-venue-submission.sh ieee my-ieee-submission --title "Edge Inference" --author "Noel Khan"
  ./scripts/generate-venue-submission.sh elsevier my-journal-submission --title "Systems Reliability"
EOF
}

if [[ $# -lt 2 ]]; then
  usage
  exit 1
fi

venue="$1"
bundle_name="$2"
shift 2

scaffold_args=()
track="N/A"
submission_url="N/A"
deadline="N/A"
corresponding="N/A"
keywords="N/A"
notes="N/A"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --title|--author|--date)
      scaffold_args+=("$1" "${2:-}")
      shift 2
      ;;
    --track)
      track="${2:-N/A}"
      shift 2
      ;;
    --url)
      submission_url="${2:-N/A}"
      shift 2
      ;;
    --deadline)
      deadline="${2:-N/A}"
      shift 2
      ;;
    --corresponding)
      corresponding="${2:-N/A}"
      shift 2
      ;;
    --keywords)
      keywords="${2:-N/A}"
      shift 2
      ;;
    --notes)
      notes="${2:-N/A}"
      shift 2
      ;;
    *)
      echo "Unknown option: $1"
      usage
      exit 1
      ;;
  esac
done

case "$venue" in
  ieee) profile="ieee"; req_template="templates/venues/ieee_requirements.md" ;;
  acm) profile="acm"; req_template="templates/venues/acm_requirements.md" ;;
  elsevier) profile="elsevier"; req_template="templates/venues/elsevier_requirements.md" ;;
  springer) profile="springer"; req_template="templates/venues/springer_requirements.md" ;;
  *)
    echo "Unsupported venue: $venue"
    usage
    exit 1
    ;;
esac

./scripts/generate-submission-bundle.sh "$bundle_name" "$profile" "${scaffold_args[@]}"

bundle_dir="bundles/submissions/${bundle_name}"
cp "$req_template" "${bundle_dir}/venue_requirements.md"

cat > "${bundle_dir}/venue_metadata.md" <<EOF
# Venue Metadata

- Venue: ${venue}
- Track/Journal: ${track}
- Submission URL: ${submission_url}
- Deadline: ${deadline}
- Corresponding author: ${corresponding}
- Keywords: ${keywords}
- Notes: ${notes}
EOF

echo "Created venue-specific submission bundle at: ${bundle_dir}"

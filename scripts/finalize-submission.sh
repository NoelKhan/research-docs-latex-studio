#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/finalize-submission.sh <venue> <bundle-name> [--title "..."] [--author "..."] [--date "..."] [--track "..."] [--url "..."] [--deadline "..."] [--corresponding "..."] [--keywords "..."] [--notes "..."] [--affiliation "..."] [--department "..."] [--institution "..."] [--email "..."] [--city "..."] [--recipient "..."] [--venue-display "..."] [--fail-on-warning]

Example:
  ./scripts/finalize-submission.sh ieee iclr-ready \
    --title "Reliable LLM Agents" --author "Noel Khan" --track "Main" \
    --url "https://openreview.net" --deadline "2026-09-10" --corresponding "Noel Khan" --keywords "agents,reliability"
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
venue_args=()
manifest_args=("--venue" "$venue")
title=""
author=""
affiliation="N/A"
department="N/A"
institution="N/A"
email=""
city="N/A"
recipient="Editor-in-Chief"
venue_display="${venue}"
fail_on_warning=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --title|--author|--date)
      scaffold_args+=("$1" "${2:-}")
      if [[ "$1" == "--title" ]]; then
        title="${2:-}"
      fi
      if [[ "$1" == "--author" ]]; then
        author="${2:-}"
      fi
      shift 2
      ;;
    --track)
      venue_args+=("--track" "${2:-}")
      manifest_args+=("--track" "${2:-}")
      shift 2
      ;;
    --url)
      venue_args+=("--url" "${2:-}")
      manifest_args+=("--url" "${2:-}")
      shift 2
      ;;
    --deadline)
      venue_args+=("--deadline" "${2:-}")
      manifest_args+=("--deadline" "${2:-}")
      shift 2
      ;;
    --corresponding)
      venue_args+=("--corresponding" "${2:-}")
      manifest_args+=("--corresponding" "${2:-}")
      shift 2
      ;;
    --keywords)
      venue_args+=("--keywords" "${2:-}")
      manifest_args+=("--keywords" "${2:-}")
      shift 2
      ;;
    --notes)
      venue_args+=("--notes" "${2:-}")
      shift 2
      ;;
    --affiliation)
      affiliation="${2:-N/A}"
      shift 2
      ;;
    --department)
      department="${2:-N/A}"
      shift 2
      ;;
    --institution)
      institution="${2:-N/A}"
      shift 2
      ;;
    --city)
      city="${2:-N/A}"
      shift 2
      ;;
    --recipient)
      recipient="${2:-Editor-in-Chief}"
      shift 2
      ;;
    --venue-display)
      venue_display="${2:-$venue}"
      shift 2
      ;;
    --email)
      email="${2:-}"
      shift 2
      ;;
    --fail-on-warning)
      fail_on_warning=1
      shift
      ;;
    *)
      echo "Unknown option: $1"
      usage
      exit 1
      ;;
  esac
done

./scripts/generate-venue-submission.sh "$venue" "$bundle_name" "${scaffold_args[@]}" "${venue_args[@]}"

bundle_path="bundles/submissions/${bundle_name}"

# The venue templates carry institution and email placeholders in the
# manuscript itself (\institute, \affiliation, IEEE author block).
if [[ "$institution" != "N/A" ]]; then
  REPLACEMENT="$institution" perl -pi -e 's/\QYour Institution\E/$ENV{REPLACEMENT}/g' "${bundle_path}/manuscript.tex"
fi
if [[ -n "$email" ]]; then
  REPLACEMENT="$email" perl -pi -e 's/your\.email\@example\.com/$ENV{REPLACEMENT}/g' "${bundle_path}/manuscript.tex"
fi
./scripts/customize-cover-letter.sh "${bundle_path}/cover_letter.tex" \
  --author "${author:-N/A}" \
  --affiliation "$affiliation" \
  --department "$department" \
  --institution "$institution" \
  --city "$city" \
  --recipient "$recipient" \
  --venue-display "$venue_display" \
  --title "${title:-Manuscript Title}"

./scripts/generate-submission-manifest.sh "$bundle_path" "${manifest_args[@]}"
./scripts/verify-bundle.sh "$bundle_path" submission
./scripts/package-bundle.sh "$bundle_path" --venue "$venue"
./scripts/validate-submission-consistency.sh "$bundle_path"
./scripts/enforce-venue-filenames.sh "$bundle_path" --venue "$venue"

if [[ "$fail_on_warning" -eq 1 ]]; then
  ./scripts/check-bundle-warnings.sh "$bundle_path" --fail-on-warning
else
  ./scripts/check-bundle-warnings.sh "$bundle_path"
fi

echo "Finalize complete for: ${bundle_path}"

#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/customize-cover-letter.sh <cover-letter-path> [--author "..."] [--affiliation "..."] [--department "..."] [--institution "..."] [--city "..."] [--recipient "..."] [--venue-display "..."] [--title "..."]

Example:
  ./scripts/customize-cover-letter.sh bundles/submissions/my-bundle/cover_letter.tex \
    --author "Noel Khan" --affiliation "Self-Made Lab" --department "R&D" \
    --institution "Self-Made" --city "San Francisco, USA" --recipient "Editor-in-Chief" \
    --venue-display "Elsevier Journal" --title "Reliable Agent Systems"
EOF
}

if [[ $# -lt 1 ]]; then
  usage
  exit 1
fi

file_path="$1"
shift

if [[ ! -f "$file_path" ]]; then
  echo "Cover letter file not found: $file_path"
  exit 1
fi

author="Your Name"
affiliation="Your Affiliation"
department="Your Department"
institution="Your Institution"
city="Your City, Country"
recipient="Editor-in-Chief"
venue_display="Journal/Conference Name"
title="Your Manuscript Title"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --author) author="${2:-}"; shift 2 ;;
    --affiliation) affiliation="${2:-}"; shift 2 ;;
    --department) department="${2:-}"; shift 2 ;;
    --institution) institution="${2:-}"; shift 2 ;;
    --city) city="${2:-}"; shift 2 ;;
    --recipient) recipient="${2:-}"; shift 2 ;;
    --venue-display) venue_display="${2:-}"; shift 2 ;;
    --title) title="${2:-}"; shift 2 ;;
    *)
      echo "Unknown option: $1"
      usage
      exit 1
      ;;
  esac
done

# Escape replacement values for perl substitution.
esc() {
  printf '%s' "$1" | sed -e 's/[\\&]/\\\\&/g'
}

author_esc="$(esc "$author")"
affiliation_esc="$(esc "$affiliation")"
department_esc="$(esc "$department")"
institution_esc="$(esc "$institution")"
city_esc="$(esc "$city")"
recipient_esc="$(esc "$recipient")"
venue_display_esc="$(esc "$venue_display")"
title_esc="$(esc "$title")"

perl -0777 -i -pe "s/Your Name/${author_esc}/g; s/Your Affiliation/${affiliation_esc}/g; s/Your Department/${department_esc}/g; s/Your Institution/${institution_esc}/g; s/Your City, Country/${city_esc}/g; s/Editor-in-Chief/${recipient_esc}/g; s/Journal\/Conference Name/${venue_display_esc}/g; s/Your Manuscript Title/${title_esc}/g" "$file_path"

echo "Updated cover letter placeholders in: $file_path"

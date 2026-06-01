#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/new-doc.sh <profile> <name> [--title "..."] [--author "..."] [--date "..."]

Profiles:
  report, article, thesis, slides, poster,
  ieee, acm, elsevier, springer, creative,
  apa, chicago, grant, whitepaper,
  response, rebuttal, coverletter

Example:
  ./scripts/new-doc.sh elsevier my_sensor_paper --title "Sensor Fusion at Scale" --author "Noel Khan"
EOF
}

if [[ $# -lt 2 ]]; then
  usage
  exit 1
fi

profile="$1"
name="$2"
shift 2

custom_title=""
custom_author=""
custom_date=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --title)
      custom_title="${2:-}"
      shift 2
      ;;
    --author)
      custom_author="${2:-}"
      shift 2
      ;;
    --date)
      custom_date="${2:-}"
      shift 2
      ;;
    *)
      echo "Unknown option: $1"
      usage
      exit 1
      ;;
  esac
done

if [[ -z "$name" ]]; then
  echo "Document name cannot be empty."
  exit 1
fi

case "$profile" in
  report) source_file="src/report.tex" ;;
  article) source_file="src/article.tex" ;;
  thesis) source_file="src/thesis.tex" ;;
  slides) source_file="src/slides.tex" ;;
  poster) source_file="src/poster.tex" ;;
  ieee) source_file="src/ieee_paper.tex" ;;
  acm) source_file="src/acm_paper.tex" ;;
  elsevier) source_file="src/elsevier_paper.tex" ;;
  springer) source_file="src/springer_paper.tex" ;;
  creative) source_file="src/creative_showcase.tex" ;;
  apa) source_file="src/apa_report.tex" ;;
  chicago) source_file="src/chicago_report.tex" ;;
  grant) source_file="src/grant_proposal.tex" ;;
  whitepaper) source_file="src/whitepaper.tex" ;;
  response) source_file="src/response_to_reviewers.tex" ;;
  rebuttal) source_file="src/rebuttal_letter.tex" ;;
  coverletter) source_file="src/cover_letter.tex" ;;
  *)
    echo "Unknown profile: $profile"
    usage
    exit 1
    ;;
esac

destination_dir="drafts"
destination_file="${destination_dir}/${name}.tex"

mkdir -p "$destination_dir"
cp "$source_file" "$destination_file"

if [[ -n "$custom_title" ]]; then
  perl -0777 -i -pe "s/\\\\title(\\[[^\\]]*\\])?\{[^}]*\}/\\\\title\\1\{$custom_title\}/g" "$destination_file"
fi

if [[ -n "$custom_author" ]]; then
  perl -0777 -i -pe "s/\\\\author(\\[[^\\]]*\\])?\{[^}]*\}/\\\\author\\1\{$custom_author\}/g" "$destination_file"
fi

if [[ -n "$custom_date" ]]; then
  perl -0777 -i -pe "s/\\\\date(\\[[^\\]]*\\])?\{[^}]*\}/\\\\date\\1\{$custom_date\}/g" "$destination_file"
fi

printf 'Created: %s\n' "$destination_file"
printf 'Next: run make %s (or compile this file manually).\n' "$profile"

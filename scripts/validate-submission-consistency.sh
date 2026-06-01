#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/validate-submission-consistency.sh <bundle-path>

Checks consistency between manuscript and cover letter metadata:
- manuscript title vs cover-letter manuscript title
- manuscript lead author vs cover-letter signature author
EOF
}

if [[ $# -ne 1 ]]; then
  usage
  exit 1
fi

bundle_path="$1"
manuscript="${bundle_path}/manuscript.tex"
cover_letter="${bundle_path}/cover_letter.tex"

if [[ ! -f "$manuscript" ]]; then
  echo "Missing manuscript file: $manuscript"
  exit 1
fi

if [[ ! -f "$cover_letter" ]]; then
  echo "Missing cover letter file: $cover_letter"
  exit 1
fi

extract_first_match() {
  local file="$1"
  local regex="$2"
  perl -ne "if (/${regex}/) { print \$1; exit }" "$file"
}

trim() {
  printf '%s' "$1" | sed -E 's/^\s+//; s/\s+$//'
}

# Supports \title{...} and \title[short]{...}
manuscript_title="$(extract_first_match "$manuscript" '\\\\title(?:\[[^\]]*\])?\{([^}]*)\}')"
# Supports \author{...} and \author[inst]{...}
manuscript_author="$(extract_first_match "$manuscript" '\\\\author(?:\[[^\]]*\])?\{([^}]*)\}')"

# cover letter has "... titled \textbf{...} for consideration ..."
cover_title="$(extract_first_match "$cover_letter" '\\\\textbf\{([^}]*)\}')"
# first token in signature block before first \\
cover_author="$(extract_first_match "$cover_letter" '\\\\signature\{([^\\}]*)')"

manuscript_title="$(trim "$manuscript_title")"
manuscript_author="$(trim "$manuscript_author")"
cover_title="$(trim "$cover_title")"
cover_author="$(trim "$cover_author")"

errors=0

if [[ -z "$manuscript_title" || -z "$cover_title" ]]; then
  echo "Could not extract title from manuscript or cover letter."
  errors=1
elif [[ "$manuscript_title" != "$cover_title" ]]; then
  echo "Title mismatch:"
  echo "  manuscript: $manuscript_title"
  echo "  cover:      $cover_title"
  errors=1
fi

if [[ -z "$manuscript_author" || -z "$cover_author" ]]; then
  echo "Could not extract author from manuscript or cover letter."
  errors=1
elif [[ "$manuscript_author" != "$cover_author" ]]; then
  echo "Author mismatch:"
  echo "  manuscript: $manuscript_author"
  echo "  cover:      $cover_author"
  errors=1
fi

if [[ "$errors" -ne 0 ]]; then
  echo "Submission consistency check failed: ${bundle_path}"
  exit 1
fi

echo "Submission consistency check passed: ${bundle_path}"

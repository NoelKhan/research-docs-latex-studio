#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/lint-bundle-placeholders.sh <bundle-path>

Scans files for unresolved placeholders like:
- Your Name
- Your Institution
- your.email@example.com
- Journal/Conference Name
- TBD
EOF
}

if [[ $# -ne 1 ]]; then
  usage
  exit 1
fi

bundle_path="$1"
if [[ ! -d "$bundle_path" ]]; then
  echo "Bundle directory does not exist: $bundle_path"
  exit 1
fi

pattern='Your Name|Your Institution|your\.email@example\.com|Journal/Conference Name|Your Manuscript Title|TBD|Track/Journal:\s*$|Submission URL:\s*$|Deadline:\s*$|Corresponding author:\s*$|Keywords:\s*$|Notes:\s*$'

hits=$(rg -n -e "$pattern" "$bundle_path" --glob '*.md' --glob '*.tex' || true)

if [[ -n "$hits" ]]; then
  echo "Placeholder lint failed. Unresolved tokens found:"
  echo "$hits"
  exit 1
fi

echo "Placeholder lint passed: ${bundle_path}"

#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/check-bundle-warnings.sh <bundle-path> [--fail-on-warning]

Reports non-fatal quality warnings (can be promoted to failure with --fail-on-warning).
EOF
}

if [[ $# -lt 1 ]]; then
  usage
  exit 1
fi

bundle_path="$1"
shift

fail_on_warning=0
while [[ $# -gt 0 ]]; do
  case "$1" in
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

if [[ ! -d "$bundle_path" ]]; then
  echo "Bundle directory does not exist: $bundle_path"
  exit 1
fi

warnings=0

warn_if_match() {
  local pattern="$1"
  local label="$2"
  local hits
  hits=$(rg -n -e "$pattern" "$bundle_path" --glob '*.tex' --glob '*.md' || true)
  if [[ -n "$hits" ]]; then
    echo "Warning: ${label}"
    echo "$hits"
    warnings=$((warnings + 1))
  fi
}

warn_if_match '\\journal\{Journal Name\}' 'Elsevier journal name still generic.'
warn_if_match 'N/A' 'Some metadata fields still set to N/A.'

assets_dir="${bundle_path}/assets"
if [[ -d "$assets_dir" ]]; then
  if [[ -z "$(find "$assets_dir" -mindepth 1 -maxdepth 1 2>/dev/null)" ]]; then
    echo "Warning: assets directory is empty (${assets_dir})."
    warnings=$((warnings + 1))
  fi
fi

if [[ "$warnings" -eq 0 ]]; then
  echo "Bundle warnings check clean: ${bundle_path}"
  exit 0
fi

echo "Bundle warnings found: ${warnings}"
if [[ "$fail_on_warning" -eq 1 ]]; then
  echo "Failing because --fail-on-warning is enabled."
  exit 1
fi

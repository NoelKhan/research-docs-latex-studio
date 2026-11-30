#!/usr/bin/env bash
set -euo pipefail

missing=0

check_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing: $1"
    missing=1
  else
    echo "Found:   $1"
  fi
}

echo "Checking research-docs-latex-studio dependencies..."
check_cmd latexmk
check_cmd pdflatex
check_cmd biber
check_cmd pandoc
check_cmd rg  # ripgrep: used by the bundle checks

if [[ "$missing" -eq 1 ]]; then
  echo ""
  echo "Install on macOS with:"
  echo "  brew install --cask mactex-no-gui"
  echo "  brew install pandoc ripgrep"
  exit 1
fi

echo ""
echo "All required tools are installed."

#!/usr/bin/env bash
set -euo pipefail

prompt_choice() {
  local prompt="$1"
  shift
  local options=("$@")
  local idx=1
  echo "$prompt" >&2
  for opt in "${options[@]}"; do
    echo "  $idx) $opt" >&2
    idx=$((idx + 1))
  done
  printf "Choose an option [1-%d]: " "${#options[@]}" >&2
  read -r choice
  if [[ ! "$choice" =~ ^[0-9]+$ ]] || (( choice < 1 || choice > ${#options[@]} )); then
    echo "Invalid choice." >&2
    exit 1
  fi
  echo "${options[$((choice - 1))]}"
}

recommend_profile() {
  local venue="$1"
  local purpose="$2"
  local tone="$3"

  case "$venue" in
    IEEE) echo "ieee" ; return ;;
    ACM) echo "acm" ; return ;;
    Elsevier) echo "elsevier" ; return ;;
    Springer) echo "springer" ; return ;;
    APA) echo "apa" ; return ;;
    Chicago) echo "chicago" ; return ;;
  esac

  case "$purpose" in
    "Grant Proposal") echo "grant" ; return ;;
    "Technical Whitepaper") echo "whitepaper" ; return ;;
    "Cover Letter") echo "coverletter" ; return ;;
    "Response to Reviewers") echo "response" ; return ;;
    "Rebuttal Letter") echo "rebuttal" ; return ;;
    "Slides") echo "slides" ; return ;;
    "Poster") echo "poster" ; return ;;
  esac

  if [[ "$tone" == "Creative" ]]; then
    echo "creative"
  else
    echo "report"
  fi
}

venue=$(prompt_choice "Target venue style:" "General" "IEEE" "ACM" "Elsevier" "Springer" "APA" "Chicago")
purpose=$(prompt_choice "Primary document purpose:" "Research Report" "Grant Proposal" "Technical Whitepaper" "Cover Letter" "Response to Reviewers" "Rebuttal Letter" "Slides" "Poster")
tone=$(prompt_choice "Writing mode:" "Formal" "Creative")

profile=$(recommend_profile "$venue" "$purpose" "$tone")

echo ""
echo "Recommended profile: $profile"
printf "Create draft now? [y/N]: "
read -r create_now

if [[ "$create_now" =~ ^[Yy]$ ]]; then
  printf "Draft file name (without .tex): "
  read -r name
  printf "Title (optional): "
  read -r title
  printf "Author (optional): "
  read -r author
  printf "Date (optional): "
  read -r date_str

  cmd=("./scripts/new-doc.sh" "$profile" "$name")
  [[ -n "$title" ]] && cmd+=("--title" "$title")
  [[ -n "$author" ]] && cmd+=("--author" "$author")
  [[ -n "$date_str" ]] && cmd+=("--date" "$date_str")

  echo "Running: ${cmd[*]}"
  "${cmd[@]}"
else
  echo "No draft created. You can run: ./scripts/new-doc.sh $profile <name>"
fi

#!/usr/bin/env bash
# Local CI for research-docs-latex-studio. The pre-push gate, the Mac runner
# and the public copy's ci.yml all run this script.
#   bash ci/run.sh --fast   smoke-scripts, strict-bundle-gates (need rg)
#   bash ci/run.sh          adds build-latex (needs latexmk) and build-pandoc
#                           (needs pandoc)
# Test for the build-latex error dump: bash ci/test-build-latex.sh
# STAGES=a,b limits the run to those stages. Tools are installed by the
# workflow, not here: a stage whose tool is missing is recorded as skipped.
set -euo pipefail
# shellcheck source=/dev/null
. "$(dirname "$0")/lib.sh"
ci_init "$@"

# skip_missing <stage> <tool> <full-only: 0|1>: records a skip when the tool is
# missing, but only for stages that would have run (selected, right mode).
skip_missing() {
  [ "$3" = 1 ] && [ "$CI_MODE" != full ] && return 0
  _ci_selected "$1" || return 0
  ci_skip "$1" "$2 not installed"
}

smoke_scripts() {
  export FAIL_ON_WARNING=false
  chmod +x scripts/*.sh

  ./scripts/new-doc.sh whitepaper ci-smoke-whitepaper --title "CI Smoke" --author "Automation"
  test -f drafts/ci-smoke-whitepaper.tex

  ./scripts/generate-submission-bundle.sh ci-submission whitepaper --title "CI Bundle" --author "Automation"
  test -f bundles/submissions/ci-submission/manuscript.tex
  test -f bundles/submissions/ci-submission/cover_letter.tex

  ./scripts/generate-revision-bundle.sh ci-revision report --title "CI Revision" --author "Automation"
  test -f bundles/revisions/ci-revision/revised_manuscript.tex
  test -f bundles/revisions/ci-revision/response_to_reviewers.tex

  ./scripts/generate-venue-submission.sh ieee ci-venue --title "CI Venue" --author "Automation"
  test -f bundles/submissions/ci-venue/manuscript.tex
  test -f bundles/submissions/ci-venue/venue_requirements.md

  ./scripts/verify-bundle.sh bundles/submissions/ci-submission submission
  ./scripts/verify-bundle.sh bundles/revisions/ci-revision revision

  ./scripts/package-bundle.sh bundles/submissions/ci-submission
  test -f dist/bundles/submissions/ci-submission.zip

  ./scripts/generate-submission-manifest.sh bundles/submissions/ci-submission --venue ieee --track "Main" --url "https://example.org" --deadline "2026-01-01" --corresponding "Automation" --keywords "ci,smoke"
  test -f bundles/submissions/ci-submission/submission_manifest.md

  local extra=""
  if [[ "$FAIL_ON_WARNING" == "true" ]]; then
    extra="--fail-on-warning"
  fi
  # shellcheck disable=SC2086
  ./scripts/finalize-submission.sh springer ci-finalize --title "CI Finalize" --author "Automation" --track "Main" --url "https://example.org" --deadline "2026-01-01" --corresponding "Automation" --keywords "ci,finalize" --notes "CI smoke" --affiliation "Automation Lab" --department "Engineering" --institution "CI Org" --city "Remote" --recipient "Editor" --venue-display "Springer Conference" $extra
  test -f bundles/submissions/ci-finalize/submission_manifest.md
  test -f dist/bundles/submissions/ci-finalize-springer.zip

  ./scripts/validate-submission-consistency.sh bundles/submissions/ci-finalize
  ./scripts/enforce-venue-filenames.sh bundles/submissions/ci-finalize --venue springer

  # Placeholder lint must fail on the freshly generated bundle...
  local rc=0
  ./scripts/lint-bundle-placeholders.sh bundles/submissions/ci-submission || rc=$?
  test "$rc" -ne 0

  # ...and pass on a clean one.
  mkdir -p bundles/submissions/ci-clean/assets
  cat >bundles/submissions/ci-clean/README.md <<'EOF'
# Clean Bundle
EOF
  cat >bundles/submissions/ci-clean/manuscript.tex <<'EOF'
\title{CI Clean}
\author{Automation}
EOF
  cat >bundles/submissions/ci-clean/cover_letter.tex <<'EOF'
\opening{Dear Editor,}
EOF
  cat >bundles/submissions/ci-clean/highlights.md <<'EOF'
- Clean highlight
EOF
  cat >bundles/submissions/ci-clean/graphical_abstract.md <<'EOF'
Graphic notes complete.
EOF
  cat >bundles/submissions/ci-clean/pre_submission_checklist.md <<'EOF'
Completed.
EOF
  ./scripts/lint-bundle-placeholders.sh bundles/submissions/ci-clean

  # The wizard output goes into this run's report directory.
  printf '1\n3\n1\nn\n' | ./scripts/template-wizard.sh >"$CI_RUN/wizard.out"
  grep -q "Recommended profile: whitepaper" "$CI_RUN/wizard.out"
}

strict_bundle_gates() {
  export FAIL_ON_WARNING=true
  chmod +x scripts/*.sh

  local extra=""
  if [[ "$FAIL_ON_WARNING" == "true" ]]; then
    extra="--fail-on-warning"
  fi
  # shellcheck disable=SC2086
  ./scripts/finalize-submission.sh springer ci-strict \
    --title "Strict Bundle" --author "Automation" --date "2026-01-01" \
    --track "Main" --url "https://example.org" --deadline "2026-01-01" \
    --corresponding "Automation" --keywords "strict,ci" --notes "Strict gate" \
    --affiliation "Automation Lab" --department "Engineering" --institution "CI Org" --email "ci@example.org" \
    --city "Remote" --recipient "Editor" --venue-display "Springer Conference" $extra

  test -f bundles/submissions/ci-strict/submission_manifest.md
  ./scripts/lint-bundle-placeholders.sh bundles/submissions/ci-strict
  test -f dist/bundles/submissions/ci-strict-springer.zip
  ./scripts/validate-submission-consistency.sh bundles/submissions/ci-strict
  ./scripts/enforce-venue-filenames.sh bundles/submissions/ci-strict --venue springer
}

build_latex() {
  # -k: build every document, so one run lists all that fail
  local rc=0 log
  make -k all-pdf || rc=$?
  if [ "$rc" -ne 0 ]; then
    for log in build/*.log; do
      [ -f "$log" ] || continue
      # -file-line-error writes errors as file:line: message
      if grep -q -E '^(!|[^ :]+:[0-9]+: )' "$log"; then
        echo "== $log"
        # sed, not head: head exits after 40 lines, grep then dies of SIGPIPE
        # and pipefail + errexit end the stage before the other logs.
        grep -n -E -A4 '^(!|[^ :]+:[0-9]+: )' "$log" | sed -n '1,40p'
      fi
    done
  fi
  return "$rc"
}

build_pandoc() {
  make html
  make docx
  make epub
}

if command -v rg >/dev/null 2>&1; then
  ci_stage smoke-scripts smoke_scripts
  ci_stage strict-bundle-gates strict_bundle_gates
else
  skip_missing smoke-scripts rg 0
  skip_missing strict-bundle-gates rg 0
fi

if command -v latexmk >/dev/null 2>&1; then
  ci_full_stage build-latex build_latex
else
  skip_missing build-latex latexmk 1
fi

if command -v pandoc >/dev/null 2>&1; then
  ci_full_stage build-pandoc build_pandoc
else
  skip_missing build-pandoc pandoc 1
fi
ci_finish

# Formats and Design Guide

This project supports multiple authoring and publishing formats from one workspace.

## Authoring Formats

- report (long-form technical report): src/report.tex
- article (journal paper): src/article.tex
- thesis/dissertation (book-like structure): src/thesis.tex
- slides (conference and class presentations): src/slides.tex
- poster (conference poster): src/poster.tex
- IEEE conference paper: src/ieee_paper.tex
- ACM paper: src/acm_paper.tex
- Elsevier paper: src/elsevier_paper.tex
- Springer LNCS paper: src/springer_paper.tex
- APA-style report: src/apa_report.tex
- Chicago-style report: src/chicago_report.tex
- Grant proposal: src/grant_proposal.tex
- Technical whitepaper: src/whitepaper.tex
- Response to reviewers: src/response_to_reviewers.tex
- Rebuttal letter: src/rebuttal_letter.tex
- Submission cover letter: src/cover_letter.tex
- creative showcase report: src/creative_showcase.tex
- markdown manuscript (cross-platform publishing): src/manuscript.md

## Output Formats

- PDF via LaTeX (all .tex templates)
- HTML via Pandoc from manuscript.md
- DOCX via Pandoc from manuscript.md
- EPUB via Pandoc from manuscript.md

## Illustration Types Included

- TikZ process diagram: figures/architecture.tikz
- PGFPlots performance chart: figures/performance_plot.tikz
- Structured table with aligned numerics: src/report.tex
- Longtable for multi-page evidence logs: src/report.tex
- Algorithm pseudocode block: src/report.tex
- Equation and theorem/proof examples: src/report.tex

## Design Levers for Creativity

- Typography: change document class and package stack in src/preamble.tex
- Color systems: introduce custom xcolor palettes and themed boxes
- Layout density: control geometry and line spacing in src/preamble.tex
- Figure style: adjust line weights, marker sets, and labels in figures/*.tikz
- Academic voice vs narrative voice: maintain dual versions in report.tex and manuscript.md
- Visual storytelling: derive talk/poster assets from report core sections

## Build Matrix

- make report
- make article
- make thesis
- make slides
- make poster
- make all-pdf
- make ieee
- make acm
- make creative
- make elsevier
- make springer
- make apa
- make chicago
- make grant
- make whitepaper
- make response
- make rebuttal
- make coverletter
- make html
- make docx
- make epub

## One-Command Draft Generator

- Script: scripts/new-doc.sh
- Profiles: report, article, thesis, slides, poster, ieee, acm, elsevier, springer, creative, apa, chicago, grant, whitepaper, response, rebuttal, coverletter
- Command: ./scripts/new-doc.sh <profile> <name> [--title "..."] [--author "..."] [--date "..."]

## Interactive Chooser

- Script: scripts/template-wizard.sh
- Purpose: recommends a profile from venue + purpose + writing mode and can auto-create drafts.

## Review Cycle Ops

- Pre-submission checklist: checklists/pre_submission_checklist.md
- Camera-ready checklist: checklists/camera_ready_checklist.md

## Submission Package Assets

- Highlights template: templates/highlights.md
- Graphical abstract notes: templates/graphical_abstract.md
- Revision changelog template: templates/revision_changelog.md

## Bundle Generators

- Initial submission bundle: scripts/generate-submission-bundle.sh
- Revision bundle: scripts/generate-revision-bundle.sh
- Venue-specific submission bundle: scripts/generate-venue-submission.sh
- Submission manifest generator: scripts/generate-submission-manifest.sh
- One-command finalize pipeline: scripts/finalize-submission.sh
- Placeholder linting: scripts/lint-bundle-placeholders.sh
- Cover letter placeholder customization: scripts/customize-cover-letter.sh
- Manuscript/cover-letter consistency check: scripts/validate-submission-consistency.sh
- Venue filename policy check: scripts/enforce-venue-filenames.sh
- Warning scanner (optional strict mode): scripts/check-bundle-warnings.sh
- Bundle verification: scripts/verify-bundle.sh
- Bundle ZIP packaging: scripts/package-bundle.sh
- Output directories: bundles/submissions/ and bundles/revisions/

ZIP naming behavior:
- Default: <bundle-name>.zip
- Venue-aware (submission bundles): <bundle-name>-<venue>.zip
- Optional extra label: <bundle-name>-<venue>-<label>.zip

## Venue Requirement Templates

- templates/venues/ieee_requirements.md
- templates/venues/acm_requirements.md
- templates/venues/elsevier_requirements.md
- templates/venues/springer_requirements.md

## Optional High-End Additions

- Quarto for executable notebooks and publication websites
- CI compile checks with latexmk in GitHub Actions
- Venue-specific publishing with IEEEtran and acmart templates
- Zotero Better BibTeX auto-sync into refs/references.bib
- Vale or LTeX for writing quality gates

# Research Docs LaTeX Studio

A complete, creativity-first research writing project for academic and professional documents.

This workspace is designed to help you write intense, publication-grade reports with:

- High-quality typography and equations
- Advanced tables and figures
- Citation workflows
- Multiple document formats (report, article, thesis, slides, poster, IEEE paper, ACM paper, Elsevier paper, Springer paper, APA report, Chicago report, grant proposal, whitepaper, response-to-reviewers, rebuttal letter, creative showcase)
- Multi-output publishing (PDF, HTML, DOCX, EPUB)

## Recommended Tech Stack

Primary stack (highly recommended):

- TeX distribution: MacTeX (or TeX Live)
- Build engine: latexmk
- Bibliography: biber + biblatex
- Conversion: pandoc + citeproc
- Writing editor: VS Code + LaTeX Workshop extension
- Reference manager: Zotero (Better BibTeX auto-export to .bib)
- Diagram tooling: TikZ/PGFPlots (in-document), draw.io/Inkscape (external)
- Optional language quality: LTeX or Vale

## Project Layout

- src/report.tex: Main long-form research report template
- src/article.tex: Journal-style article template
- src/thesis.tex: Thesis/dissertation scaffold
- src/slides.tex: Beamer presentation template
- src/poster.tex: Conference poster template
- src/ieee_paper.tex: IEEE conference paper template
- src/acm_paper.tex: ACM paper template
- src/elsevier_paper.tex: Elsevier submission template
- src/springer_paper.tex: Springer LNCS template
- src/apa_report.tex: APA-style report template
- src/chicago_report.tex: Chicago-style report template
- src/grant_proposal.tex: Grant proposal template
- src/whitepaper.tex: Technical whitepaper template
- src/response_to_reviewers.tex: Point-by-point review response template
- src/rebuttal_letter.tex: Concise rebuttal letter template
- src/cover_letter.tex: Journal/conference submission cover letter template
- src/creative_showcase.tex: Design-heavy creative research template
- src/manuscript.md: Pandoc markdown source for multi-format exports
- src/preamble.tex: Shared package and macro setup
- styles/researchstudio.sty: Optional style layer with callouts and page branding
- refs/references.bib: Bibliography database
- figures/architecture.tikz: TikZ figure example
- figures/performance_plot.tikz: PGFPlots chart example
- Makefile: Build and export commands

## Quick Start

1. Install dependencies:

```bash
brew install --cask mactex-no-gui
brew install pandoc ripgrep   # ripgrep is used by the bundle check scripts
```

2. Build the report PDF:

```bash
cd research-docs-latex-studio
make report
```

3. Build all PDF templates:

```bash
make all-pdf
```

4. Export markdown manuscript to web and office formats:

```bash
make html
make docx
make epub
```

## Build Commands

- make report: Build report PDF
- make article: Build article PDF
- make thesis: Build thesis PDF
- make slides: Build slide deck PDF
- make poster: Build poster PDF
- make ieee: Build IEEE-style PDF
- make acm: Build ACM-style PDF
- make creative: Build creative showcase PDF
- make elsevier: Build Elsevier-style PDF
- make springer: Build Springer-style PDF
- make apa: Build APA-style PDF
- make chicago: Build Chicago-style PDF
- make grant: Build grant proposal PDF
- make whitepaper: Build whitepaper PDF
- make response: Build response-to-reviewers PDF
- make rebuttal: Build rebuttal-letter PDF
- make coverletter: Build cover-letter PDF
- make all-pdf: Build all PDF outputs
- make bundle-submission: Show submission-bundle generator usage
- make bundle-revision: Show revision-bundle generator usage
- make bundle-venue: Show venue-specific bundle generator usage
- make bundle-verify: Show bundle verification usage
- make bundle-package: Show bundle ZIP packaging usage
- make bundle-manifest: Show submission-manifest generator usage
- make bundle-finalize: Show one-command finalize pipeline usage
- make bundle-lint: Show bundle placeholder-lint usage
- make bundle-consistency: Show manuscript/cover-letter consistency check usage
- make bundle-venue-policy: Show venue filename policy check usage
- make bundle-warnings: Show warning scan usage (optional fail mode)
- make html: Export manuscript to HTML
- make docx: Export manuscript to DOCX
- make epub: Export manuscript to EPUB
- make watch-report: Live rebuild while editing report
- make clean: Clean all generated artifacts

## Notes on Creativity and Design Range

Use this studio to mix rigorous academia and bold visual storytelling:

- Theorem/proof blocks for formal writing
- Multi-panel figures and custom TikZ illustrations
- Data-heavy tables with longtable and siunitx alignment
- Algorithm pseudocode blocks
- Styled callout boxes and appendices
- Beamer themes for polished talks
- Poster mode for conferences

## Typical Workflow

1. Draft structure in src/report.tex.
2. Add references to refs/references.bib.
3. Build figures in figures/\*.tikz.
4. Compile with make report.
5. Derive condensed versions in article/slides/poster.
6. Export outreach versions via pandoc (HTML/DOCX/EPUB).

## CI Automation

This workspace now includes GitHub Actions automation at:

- .github/workflows/research-docs-latex-studio.yml

It automatically:

- Builds all LaTeX PDFs on pushes and pull requests that touch this project
- Builds HTML/DOCX/EPUB exports from manuscript.md
- Uploads generated artifacts for download

## Fast Scaffolding

Create a new draft from any profile:

```bash
./scripts/new-doc.sh <profile> <name> [--title "..."] [--author "..."] [--date "..."]
```

Example:

```bash
./scripts/new-doc.sh springer battery-management-paper --title "Battery Management at Scale" --author "Noel Khan"
```

This creates:

- drafts/battery-management-paper.tex

Available profiles also include:

- response
- rebuttal
- coverletter

## Interactive Template Chooser

Use the wizard to pick a profile based on venue, purpose, and writing mode:

```bash
./scripts/template-wizard.sh
```

The wizard can optionally scaffold a draft automatically.

## Bundle Generators

Generate a complete initial-submission package:

```bash
./scripts/generate-submission-bundle.sh <bundle-name> <profile> [--title "..."] [--author "..."] [--date "..."]
```

Generate a complete revision-cycle package:

```bash
./scripts/generate-revision-bundle.sh <bundle-name> <profile> [--title "..."] [--author "..."] [--date "..."]
```

Generate a venue-specific submission package:

```bash
./scripts/generate-venue-submission.sh <venue> <bundle-name> [--title "..."] [--author "..."] [--date "..."] [--track "..."] [--url "..."] [--deadline "..."] [--corresponding "..."] [--keywords "..."] [--notes "..."]
```

Supported venues:

- ieee
- acm
- elsevier
- springer

Verify required files in a bundle:

```bash
./scripts/verify-bundle.sh <bundle-path> <submission|revision>
```

Create a ZIP archive for upload/sharing:

```bash
./scripts/package-bundle.sh <bundle-path> [--venue <name>] [--label <name>]
```

Generate or refresh a submission manifest (metadata + file map):

```bash
./scripts/generate-submission-manifest.sh <bundle-path> --venue <name> [--track "..."] [--url "..."] [--deadline "..."] [--corresponding "..."] [--keywords "..."]
```

Run one command to generate venue bundle, create manifest, verify, and package:

```bash
./scripts/finalize-submission.sh <venue> <bundle-name> [--title "..."] [--author "..."] [--date "..."] [--track "..."] [--url "..."] [--deadline "..."] [--corresponding "..."] [--keywords "..."] [--notes "..."] [--affiliation "..."] [--department "..."] [--institution "..."] [--city "..."] [--recipient "..."] [--venue-display "..."] [--fail-on-warning]
```

Lint a bundle for unresolved placeholders before submission:

```bash
./scripts/lint-bundle-placeholders.sh <bundle-path>
```

Validate manuscript and cover-letter consistency:

```bash
./scripts/validate-submission-consistency.sh <bundle-path>
```

Enforce venue file naming policy:

```bash
./scripts/enforce-venue-filenames.sh <bundle-path> --venue <ieee|acm|elsevier|springer>
```

Run warning checks (optionally fail on warnings):

```bash
./scripts/check-bundle-warnings.sh <bundle-path> [--fail-on-warning]
```

Auto-fill cover letter placeholders directly (advanced usage):

```bash
./scripts/customize-cover-letter.sh <cover-letter-path> [--author "..."] [--affiliation "..."] [--department "..."] [--institution "..."] [--city "..."] [--recipient "..."] [--venue-display "..."] [--title "..."]
```

These create structured folders under:

- bundles/submissions/
- bundles/revisions/

Each bundle includes manuscript seed files, review-cycle docs, checklists, and an assets folder.

## Submission Checklists

- checklists/pre_submission_checklist.md
- checklists/camera_ready_checklist.md

## Submission Support Templates

- templates/highlights.md
- templates/graphical_abstract.md
- templates/revision_changelog.md
- templates/venues/ieee_requirements.md
- templates/venues/acm_requirements.md
- templates/venues/elsevier_requirements.md
- templates/venues/springer_requirements.md

## Citation Example

In LaTeX files, cite with:

```tex
Recent work confirms this trend \parencite{knuth1984texbook}.
```

Then print bibliography with:

```tex
\printbibliography
```

# Research Docs LaTeX Studio

A LaTeX and pandoc workspace for academic and technical writing. It has two parts:

- **17 document templates**: journal papers in the IEEE, ACM, Elsevier and Springer classes,
  APA and Chicago reports, a thesis, slides, a poster, a grant proposal, a whitepaper and the
  review-cycle letters. They share a bibliography, TikZ/PGFPlots figures and an optional style
  layer.
- **A submission pipeline in shell**: it turns a template into a venue-ready bundle. The steps
  scaffold the bundle, fill in metadata, lint for leftover placeholders, check that the
  manuscript and cover letter agree, enforce the venue's file names, and zip the result.

CI builds every PDF and the HTML/DOCX/EPUB exports, and runs the whole pipeline end to end,
including a strict run that fails on any warning.

## Quick start

You need a TeX distribution with `latexmk` and `biber`, plus `pandoc` and `ripgrep` (the bundle
checks use `rg`).

```bash
# macOS
brew install --cask mactex-no-gui
brew install pandoc ripgrep

# Debian/Ubuntu
sudo apt-get install texlive-full biber latexmk pandoc ripgrep
```

```bash
./scripts/check-deps.sh   # confirms the tools are on PATH
make report               # build/report.pdf
make all-pdf              # every template
make html docx epub       # exports of src/manuscript.md
make clean
```

## Templates

| `make` target | Source                          | Class        |
| ------------- | ------------------------------- | ------------ |
| `report`      | `src/report.tex`                | `report`     |
| `article`     | `src/article.tex`               | `article`    |
| `thesis`      | `src/thesis.tex`                | `book`       |
| `slides`      | `src/slides.tex`                | `beamer`     |
| `poster`      | `src/poster.tex`                | `article`    |
| `ieee`        | `src/ieee_paper.tex`            | `IEEEtran`   |
| `acm`         | `src/acm_paper.tex`             | `acmart`     |
| `elsevier`    | `src/elsevier_paper.tex`        | `elsarticle` |
| `springer`    | `src/springer_paper.tex`        | `llncs`      |
| `apa`         | `src/apa_report.tex`            | `apa7`       |
| `chicago`     | `src/chicago_report.tex`        | `report`     |
| `creative`    | `src/creative_showcase.tex`     | `report`     |
| `grant`       | `src/grant_proposal.tex`        | `article`    |
| `whitepaper`  | `src/whitepaper.tex`            | `article`    |
| `response`    | `src/response_to_reviewers.tex` | `article`    |
| `rebuttal`    | `src/rebuttal_letter.tex`       | `article`    |
| `coverletter` | `src/cover_letter.tex`          | `letter`     |

`src/preamble.tex` is the shared package and macro setup for the report, article, thesis and
creative templates. The venue classes bring their own. `FORMATS_AND_DESIGN_GUIDE.md` covers
when to use which template and the design choices behind them.

## Submission pipeline

Start a document from any template:

```bash
./scripts/new-doc.sh springer battery-paper --title "Battery Management at Scale" --author "Ada Lovelace"
# -> drafts/battery-paper.tex
./scripts/template-wizard.sh   # or pick a template by venue, purpose and tone
```

Or go straight to a finished bundle in one command. This is the call CI runs with
`--fail-on-warning`:

```bash
./scripts/finalize-submission.sh springer my-paper \
  --title "Battery Management at Scale" --author "Ada Lovelace" \
  --track "Main" --url "https://example.org/submit" --deadline "2027-03-01" \
  --corresponding "Ada Lovelace" --keywords "batteries,control" --notes "First submission" \
  --affiliation "Energy Lab" --department "Engineering" --institution "Example University" \
  --email "ada@example.org" --city "London" --recipient "Program Chair" \
  --venue-display "Springer Conference" --fail-on-warning
```

That produces `bundles/submissions/my-paper/` (manuscript, cover letter, highlights,
graphical abstract, pre-submission checklist, venue metadata and requirements, and a manifest) and
`dist/bundles/submissions/my-paper-springer.zip`. Each step is also a script of its own:

| Script                               | What it does                                                     |
| ------------------------------------ | ---------------------------------------------------------------- |
| `generate-submission-bundle.sh`      | Scaffold an initial-submission bundle from a template            |
| `generate-revision-bundle.sh`        | Scaffold a revision bundle (revised manuscript, response, log)   |
| `generate-venue-submission.sh`       | Scaffold a bundle for `ieee`, `acm`, `elsevier` or `springer`    |
| `customize-cover-letter.sh`          | Fill the cover letter's author, affiliation and recipient        |
| `generate-submission-manifest.sh`    | Write the bundle's metadata and file map                         |
| `verify-bundle.sh`                   | Check that a submission or revision bundle has its files         |
| `lint-bundle-placeholders.sh`        | Fail on leftover placeholders ("Your Name", "TBD", ...)          |
| `validate-submission-consistency.sh` | Check that manuscript and cover letter agree on title and author |
| `enforce-venue-filenames.sh`         | Enforce the venue's file naming policy                           |
| `check-bundle-warnings.sh`           | Report soft problems; `--fail-on-warning` makes them fatal       |
| `package-bundle.sh`                  | Zip a bundle into `dist/`                                        |

`bundles/*/sample-*` are worked examples of each bundle type. Anything else the scripts write
(`drafts/`, other bundles, `dist/`, `build/`) is ignored by git.

## Layout

```
src/          document templates, shared preamble, manuscript.md for pandoc
styles/       researchstudio.sty: optional callouts and page branding
figures/      TikZ and PGFPlots figures shared by the templates
refs/         references.bib
templates/    highlights, graphical abstract, revision log, per-venue requirements
checklists/   pre-submission and camera-ready checklists
scripts/      the submission pipeline and helpers
bundles/      sample bundles
```

## Citations

The report, article, thesis, creative and Chicago templates use biblatex and biber with
`\parencite{key}`. The IEEE, ACM, Elsevier and Springer papers use BibTeX with `\cite{key}`. Both read `refs/references.bib`, and latexmk picks
the right tool for each.

## License

MIT, see [LICENSE](LICENSE).

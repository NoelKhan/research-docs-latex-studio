LATEXMK := latexmk
PANDOC := pandoc
BUILD_DIR := build

REPORT_SRC := src/report.tex
ARTICLE_SRC := src/article.tex
THESIS_SRC := src/thesis.tex
SLIDES_SRC := src/slides.tex
POSTER_SRC := src/poster.tex
IEEE_SRC := src/ieee_paper.tex
ACM_SRC := src/acm_paper.tex
CREATIVE_SRC := src/creative_showcase.tex
ELSEVIER_SRC := src/elsevier_paper.tex
SPRINGER_SRC := src/springer_paper.tex
APA_SRC := src/apa_report.tex
CHICAGO_SRC := src/chicago_report.tex
GRANT_SRC := src/grant_proposal.tex
WHITEPAPER_SRC := src/whitepaper.tex
RESPONSE_SRC := src/response_to_reviewers.tex
REBUTTAL_SRC := src/rebuttal_letter.tex
COVERLETTER_SRC := src/cover_letter.tex
MANUSCRIPT_MD := src/manuscript.md
BIB := refs/references.bib

.PHONY: report article thesis slides poster ieee acm creative elsevier springer apa chicago grant whitepaper response rebuttal coverletter all-pdf html docx epub watch-report bundle-submission bundle-revision bundle-venue bundle-verify bundle-package bundle-manifest bundle-finalize bundle-lint bundle-consistency bundle-venue-policy bundle-warnings clean

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

report: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(REPORT_SRC)

article: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(ARTICLE_SRC)

thesis: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(THESIS_SRC)

slides: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(SLIDES_SRC)

poster: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(POSTER_SRC)

ieee: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(IEEE_SRC)

acm: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(ACM_SRC)

creative: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(CREATIVE_SRC)

elsevier: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(ELSEVIER_SRC)

springer: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(SPRINGER_SRC)

apa: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(APA_SRC)

chicago: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(CHICAGO_SRC)

grant: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(GRANT_SRC)

whitepaper: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(WHITEPAPER_SRC)

response: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(RESPONSE_SRC)

rebuttal: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(REBUTTAL_SRC)

coverletter: $(BUILD_DIR)
	$(LATEXMK) -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(COVERLETTER_SRC)

all-pdf: report article thesis slides poster ieee acm creative elsevier springer apa chicago grant whitepaper response rebuttal coverletter

html: $(BUILD_DIR)
	$(PANDOC) $(MANUSCRIPT_MD) --standalone --toc --citeproc --bibliography=$(BIB) -o $(BUILD_DIR)/manuscript.html

docx: $(BUILD_DIR)
	$(PANDOC) $(MANUSCRIPT_MD) --standalone --toc --citeproc --bibliography=$(BIB) -o $(BUILD_DIR)/manuscript.docx

epub: $(BUILD_DIR)
	$(PANDOC) $(MANUSCRIPT_MD) --standalone --toc --citeproc --bibliography=$(BIB) -o $(BUILD_DIR)/manuscript.epub

watch-report: $(BUILD_DIR)
	$(LATEXMK) -pdf -pvc -interaction=nonstopmode -file-line-error -outdir=$(BUILD_DIR) $(REPORT_SRC)

bundle-submission:
	@echo "Usage: ./scripts/generate-submission-bundle.sh <bundle-name> <profile> [--title ...] [--author ...] [--date ...]"

bundle-revision:
	@echo "Usage: ./scripts/generate-revision-bundle.sh <bundle-name> <profile> [--title ...] [--author ...] [--date ...]"

bundle-venue:
	@echo "Usage: ./scripts/generate-venue-submission.sh <venue> <bundle-name> [--title ...] [--author ...] [--date ...] [--track ...] [--url ...] [--deadline ...] [--corresponding ...] [--keywords ...] [--notes ...]"

bundle-verify:
	@echo "Usage: ./scripts/verify-bundle.sh <bundle-path> <submission|revision>"

bundle-package:
	@echo "Usage: ./scripts/package-bundle.sh <bundle-path> [--venue <name>] [--label <name>]"

bundle-manifest:
	@echo "Usage: ./scripts/generate-submission-manifest.sh <bundle-path> --venue <name> [--track ...] [--url ...] [--deadline ...] [--corresponding ...] [--keywords ...]"

bundle-finalize:
	@echo "Usage: ./scripts/finalize-submission.sh <venue> <bundle-name> [--title ...] [--author ...] [--date ...] [--track ...] [--url ...] [--deadline ...] [--corresponding ...] [--keywords ...] [--notes ...] [--affiliation ...] [--department ...] [--institution ...] [--city ...] [--recipient ...] [--venue-display ...]"

bundle-lint:
	@echo "Usage: ./scripts/lint-bundle-placeholders.sh <bundle-path>"

bundle-consistency:
	@echo "Usage: ./scripts/validate-submission-consistency.sh <bundle-path>"

bundle-venue-policy:
	@echo "Usage: ./scripts/enforce-venue-filenames.sh <bundle-path> --venue <ieee|acm|elsevier|springer>"

bundle-warnings:
	@echo "Usage: ./scripts/check-bundle-warnings.sh <bundle-path> [--fail-on-warning]"

clean:
	$(LATEXMK) -C
	rm -rf $(BUILD_DIR)

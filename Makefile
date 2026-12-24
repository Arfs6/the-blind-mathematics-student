# Build targets for The Blind Mathematics Student.
#
# Outputs:
#   PDF      pdflatex                       -> the-blind-mathematics-student.pdf
#   HTML     make4ht "mathjax"              -> site/<stem>.html (+ CSS, SVGs)
#   EPUB     tex4ebook -f epub3             -> the-blind-mathematics-student.epub
#   Markdown Pandoc on scripts/flatten.sh  -> the-blind-mathematics-student.md
#
# HTML and EPUB are built with tex4ht because it renders the real LaTeX,
# including TikZ diagrams, MathJax, and the book's \authorprompt boxes.
STEM := the-blind-mathematics-student

.PHONY: all pdf html epub markdown clean distclean version-check bump-major bump-minor bump-patch

all: pdf html epub markdown

pdf:
	pdflatex -interaction=nonstopmode -halt-on-error $(STEM).tex
	pdflatex -interaction=nonstopmode -halt-on-error $(STEM).tex
	pdflatex -interaction=nonstopmode -halt-on-error $(STEM).tex

html:
	rm -rf site && mkdir -p site
	make4ht -a debug $(STEM).tex "mathjax" "" "" "-interaction=nonstopmode"
	mv $(STEM).html $(STEM).css $(STEM)*x.svg site/
	mkdir -p site/figures && cp figures/*.jpg site/figures/
	@echo "HTML book: site/$(STEM).html"

epub:
	rm -f $(STEM).epub
	tex4ebook -f epub3 $(STEM).tex
	mv $(STEM)-epub3/$(STEM).epub $(STEM).epub
	rm -rf $(STEM)-epub3
	@test -s $(STEM).epub || { echo "error: tex4ebook did not produce $(STEM).epub"; exit 1; }
	@echo "EPUB book: $(STEM).epub"

markdown:
	bash scripts/flatten.sh
	pandoc flat.tex -o $(STEM).md --to=gfm

clean:
	rm -f flat.tex *.aux *.out *.toc *.log *.idx *.ilg *.ind *.fls *.fdb_latexmk *.synctex.gz *.bak0
	rm -f *.4ct *.4tc *.dvi *.idv *.lg *.xref *x.svg *.xhtml *.ncx *.opf *.tmp *.css flat.tex.macros
	rm -rf site OEBPS META-INF $(STEM)-epub3
	rm -f indent.log

distclean: clean
	rm -f $(STEM).pdf $(STEM).html $(STEM).epub $(STEM).md

version-check:
	bash scripts/version.sh check

bump-major:
	bash scripts/version.sh bump major

bump-minor:
	bash scripts/version.sh bump minor

bump-patch:
	bash scripts/version.sh bump patch

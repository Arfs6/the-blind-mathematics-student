# The Blind Mathematics Student

**Writing and Reading Mathematics at University**

An open book (CC BY-SA 4.0) about studying mathematics as a blind student at
university, written from the author's own experience as a Nigerian blind
university student. It covers the four methods for writing and reading
mathematics — braille, typewriter, human transcriber, and computer — and for
each method answers: what tools are needed, what must be learned, where to
learn it, how long proficiency takes, and what a worked exercise looks like.

Intended readers: blind students first; sighted teachers, transcribers,
guardians, and caretakers also.

> Status: draft in progress. Blocks marked **AUTHOR PROMPT — experience
> needed** in the text are placeholders for the author's own experience and
> are being filled in chapter by chapter. Nothing in those boxes is invented.

## Read the book

- **Online (GitHub Pages):** https://arfs6.github.io/the-blind-mathematics-student/
- **Downloads:** the latest release provides PDF, EPUB, HTML, and Markdown.

## Licence

Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0).
See `LICENSE.NOTICE.txt`. Sourced photographs are credited, with licences, in
`figures/ATTRIBUTION.md`.

## Building locally

Requirements: a TeX installation with **tex4ht** (`make4ht`, `tex4ebook`,
`dvisvgm`, and the `tidy` HTML tool that tex4ebook uses to validate the EPUB),
plus [Pandoc](https://pandoc.org/) for the Markdown target and `make`.
`latexpand` is used by `scripts/flatten.sh` when available, with an awk
fallback built in.

```sh
make pdf        # the-blind-mathematics-student.pdf (pdflatex)
make html       # HTML book with MathJax, in site/ (make4ht)
make epub       # EPUB for e-readers (tex4ebook)
make markdown   # GitHub-flavoured Markdown (Pandoc)
make all        # everything
make clean      # remove intermediates: flat.tex, *.aux/*.toc/*.log, site/, tex4ht/epub scratch (keeps built book files)
make distclean  # clean, plus remove the built PDF/HTML/EPUB/Markdown
```

HTML and EPUB are built directly from the LaTeX with tex4ht, so TikZ
diagrams, mathematics, and the author's boxes render properly. The Markdown
target flattens the chapters first (`scripts/flatten.sh`, via `latexpand` if
installed) because Pandoc drops unknown macros; the script expands the
book's `\authorprompt` and `\figureplaceholder` macros into readable text so
no gap is lost in that format.

## Repository layout

```
the-blind-mathematics-student.tex   main LaTeX file (title, licence, TOC)
chapters/                           one .tex file per chapter
figures/ATTRIBUTION.md              photo credits and licences
scripts/flatten.sh                  inlines chapters for Pandoc builds
Makefile                            local build targets
.github/workflows/pages.yml         publishes the HTML book to GitHub Pages
.github/workflows/release.yml       builds PDF/EPUB/HTML/Markdown on version tags
```

## Publishing

- Pushes to `main` rebuild the GitHub Pages site automatically.
- Tagging a release (for example `v1.0.0`) builds all four formats and
  attaches them to a GitHub release.

A second book — lectures, examinations, costs, Nigerian provision, and other
logistical skills — is planned. Material for it is parked outside this
repository (in the author's personal notes) so that it is neither published
nor lost, and this book stays focused on reading and writing mathematics.

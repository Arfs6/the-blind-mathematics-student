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
>
> **Version:** `0.0.0-draft (draft)`

## Read the book

- **Online (GitHub Pages):** https://arfs6.github.io/the-blind-mathematics-student/
- **Downloads:** the latest release provides PDF, EPUB, HTML, and Markdown.

## Versioning

Cite the exact version shown on the title page when referring to a fixed
text. The format is `MAJOR.MINOR.PATCH`:

- **Major** identifies the edition. `1.x.x` is the first consumable edition;
  `2.x.x` is reserved for the expanded edition with more contributors.
- **Minor** is bumped for substantive changes, such as expanding or removing
  a paragraph or section, or reorganising material. Patch resets to `0`.
- **Patch** is bumped for grammar, spelling, punctuation, formatting, broken
  links, and other small corrections.

A `-draft` suffix means the version is still being prepared and is not a
finished release. The `VERSION` file is the source of truth; the release
workflow requires the Git tag to match it exactly (for example, version
`1.0.0` is tagged `v1.0.0`).

Normally, bump the version in the same commit as a substantive or correcting
change once the intended level is clear. Automated checks detect formatting
and synchronisation errors, but they cannot decide whether a change is
major, minor, or patch; that editorial judgement remains manual.

```sh
make version-check   # validate VERSION and synchronised copies
make bump-patch      # small corrections
make bump-minor      # substantive paragraph/section changes
make bump-major      # a new edition
```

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
make version-check  # validate VERSION and its copies in LaTeX/README
make bump-patch     # increment PATCH (small corrections)
make bump-minor     # increment MINOR and reset PATCH (substantive changes)
make bump-major     # increment MAJOR and reset MINOR/PATCH (new edition)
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
VERSION                             source of truth for the book version
chapters/                           one .tex file per chapter
figures/ATTRIBUTION.md              photo credits and licences
scripts/flatten.sh                  inlines chapters for Pandoc builds
scripts/version.sh                  validates and bumps VERSION synchronously
AGENTS.md                           versioning/build instructions for agents
CONTRIBUTORS.md                     everyone credited outside Acknowledgements
Makefile                            local build targets
.github/workflows/pages.yml         publishes the HTML book to GitHub Pages
.github/workflows/release.yml       builds PDF/EPUB/HTML/Markdown on version tags
```

## Publishing

- Pushes to `main` rebuild the GitHub Pages site automatically.
- Before tagging, remove `-draft` from the completed intended version in
  `VERSION`, synchronise and verify it with `scripts/version.sh`, commit it,
  and only then tag that commit. For example, version `1.0.0` is tagged
  `v1.0.0`.
- The release workflow checks that the Git tag exactly matches `VERSION`,
  then builds all four formats and attaches them to a GitHub release.

A second book — lectures, examinations, costs, Nigerian provision, and other
logistical skills — is planned. Material for it is parked outside this
repository (in the author's personal notes) so that it is neither published
nor lost, and this book stays focused on reading and writing mathematics.

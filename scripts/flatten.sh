#!/usr/bin/env bash
# Build flat.tex for the Markdown target only.
#
# HTML (make4ht) and EPUB (tex4ebook) consume the LaTeX directly and need no
# flattening. Pandoc, however, drops unknown macros and their arguments, so
# for Markdown we:
#   1. Inline every \input{chapters/...} file (latexpand if available,
#      otherwise awk).
#   2. Expand \authorprompt{X} to a visible AUTHOR PROMPT blockquote and
#      \figureplaceholder{A}{B} to a labelled "Figure (pending)" blockquote,
#      so the author's gaps and pending figures survive in the Markdown.
#   3. Drop the two macro definitions.
# TikZ pictures have no Markdown rendering; their captions (which already
# contain a written description for blind readers) are kept by Pandoc, and
# Pandoc emits the surrounding figure markup as raw HTML in the .md output.
set -euo pipefail
cd "$(dirname "$0")/.."

MAIN="the-blind-mathematics-student.tex"

if command -v latexpand >/dev/null 2>&1; then
  latexpand "$MAIN" 2>/dev/null | awk '/^\\documentclass/,0' > flat.tex
  echo "flattened with latexpand -> flat.tex" >&2
else
  echo "latexpand not found; inlining \\input lines with awk" >&2
  awk '
    BEGIN { depth = 0 }
    function emit(path,    line, subfile, p) {
      subfile = path
      if (subfile !~ /\.tex$/) subfile = subfile ".tex"
      depth++
      if (depth > 12) { print "inlining too deep at " path > "/dev/stderr"; exit 1 }
      while ((getline line < subfile) > 0) {
        if (line ~ /^\\input\{/) {
          p = line; sub(/^\\input\{/, "", p); sub(/\}.*/, "", p)
          emit(p)
        } else print line
      }
      close(subfile)
      depth--
    }
    /^\\input\{/ {
      p = $0; sub(/^\\input\{/, "", p); sub(/\}.*/, "", p)
      emit(p); next
    }
    { print }
  ' "$MAIN" > flat.tex
fi

# --- Expand \authorprompt{...} (brace-matched, local string only) ----------
awk '
  function balanced(s,    d, i, c, out) {
    d = 1; out = ""
    for (i = 1; i <= length(s); i++) {
      c = substr(s, i, 1)
      if (c == "{") d++
      else if (c == "}") {
        d--
        if (d == 0) { REST = substr(s, i + 1); return out }
      }
      out = out c
    }
    REST = ""
    return out
  }
  function expand_prompts(line,    out, pos, after, body, macro) {
    out = ""
    while (length(line) > 0) {
      pos = index(line, "\\authorpromptinline{")
      macro = "\\authorpromptinline{"
      if (pos == 0) { pos = index(line, "\\authorprompt{"); macro = "\\authorprompt{" }
      if (pos == 0) { out = out line; break }
      out = out substr(line, 1, pos - 1)
      after = substr(line, pos + length(macro))
      body = balanced(after)
      if (macro == "\\authorpromptinline{")
        out = out "**[AUTHOR PROMPT]** " body
      else
        out = out "\n\n> **AUTHOR PROMPT --- experience needed:** " body "\n\n"
      line = REST
    }
    return out
  }
  {
    if (index($0, "\\authorprompt") > 0) { printf "%s", expand_prompts($0); printf "\n" }
    else print
  }
' flat.tex > flat.tex.macros
mv flat.tex.macros flat.tex

# --- Expand \figureplaceholder{A}{B} ---------------------------------------
awk '
  function balanced2(s,    d, i, c, out) {
    d = 1; out = ""
    for (i = 1; i <= length(s); i++) {
      c = substr(s, i, 1)
      if (c == "{") d++
      else if (c == "}") {
        d--
        if (d == 0) { REST2 = substr(s, i + 1); return out }
      }
      out = out c
    }
    REST2 = ""
    return out
  }
  function expand_figs(line,    out, pos, s, a, b) {
    out = ""
    while ((pos = index(line, "\\figureplaceholder{")) > 0) {
      out = out substr(line, 1, pos - 1)
      s = substr(line, pos + length("\\figureplaceholder{"))
      a = balanced2(s); s = REST2
      sub(/^\{/, "", s)
      b = balanced2(s); s = REST2
      out = out "\n\n> **Figure (pending):** " a " _" b "_\n\n"
      line = s
    }
    return out line
  }
  {
    if (index($0, "\\figureplaceholder{") > 0) { printf "%s", expand_figs($0); printf "\n" }
    else print
  }
' flat.tex > flat.tex.macros
mv flat.tex.macros flat.tex

# --- Remove the macro definitions so they never reach Pandoc ---------------
# The two definitions are contiguous in the preamble, just before \title.
awk '
  /^\\newcommand\{\\authorprompt(inline)?\}/ { skip = 1 }
  /^\\title/ { skip = 0 }
  !skip { print }
' flat.tex > flat.tex.macros
mv flat.tex.macros flat.tex

# --- Sanity checks ----------------------------------------------------------
grep -q '^\\end{document}' flat.tex || { echo "error: flat.tex is missing \\end{document}" >&2; exit 1; }
grep -q '^\\chapter' flat.tex || { echo "error: chapters missing from flat.tex" >&2; exit 1; }
grep -q 'AUTHOR PROMPT' flat.tex || { echo "error: author prompts did not survive flattening" >&2; exit 1; }
if grep -qE '\\(authorprompt|authorpromptinline|figureplaceholder)\{' flat.tex; then
  echo "error: unexpanded book macro remains in flat.tex (macro may span lines; keep prompts on one line)" >&2
  grep -nE '\\(authorprompt|authorpromptinline|figureplaceholder)\{' flat.tex >&2
  exit 1
fi
# Figure placeholders are optional: only check that none are left unexpanded
# (the residual-macro check above covers that). Their count is reported.
if grep -q 'Figure (pending)' flat.tex; then
  echo "note: $(grep -c 'Figure (pending)' flat.tex) figure placeholder(s) still pending" >&2
fi
echo "flattened -> flat.tex ($(wc -l < flat.tex) lines, $(grep -c 'AUTHOR PROMPT' flat.tex) author prompts, $(grep -c 'Figure (pending)' flat.tex || true) figure placeholders)" >&2

#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION_FILE="$ROOT/VERSION"
TEX_FILE="$ROOT/the-blind-mathematics-student.tex"
README_FILE="$ROOT/README.md"

usage() {
  cat >&2 <<'EOF'
Usage: scripts/version.sh <command> [major|minor|patch]

Commands:
  check              Validate VERSION and its synchronisation in the book/README
  print              Print the current VERSION value
  bump major|minor|patch
                     Update VERSION and synchronise the LaTeX and README copies
EOF
}

read_version() {
  [[ -f "$VERSION_FILE" ]] || { echo "error: VERSION file not found: $VERSION_FILE" >&2; exit 1; }
  local value
  value="$(tr -d '[:space:]' < "$VERSION_FILE")"
  if [[ ! "$value" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-draft)?$ ]]; then
    echo "error: VERSION must be MAJOR.MINOR.PATCH or MAJOR.MINOR.PATCH-draft; got '$value'" >&2
    exit 1
  fi
  printf '%s' "$value"
}

split_version() {
  local value="$1"
  local base="${value%-draft}"
  IFS='.' read -r MAJOR MINOR PATCH <<< "$base"
  if [[ "$value" == *-draft ]]; then
    DRAFT=1
  else
    DRAFT=0
  fi
}

sync_files() {
  local desired="$1"
  local display="$desired"
  [[ "$DRAFT" -eq 1 ]] && display="$desired (draft)"

  python3 - "$TEX_FILE" "$README_FILE" "$desired" "$display" <<'PY'
import re, sys
tex_path, readme_path, desired, display = sys.argv[1:5]
text = open(tex_path, encoding='utf-8').read()
new_text, count = re.subn(
    r'(\\newcommand\{\\bookversion\}\{)[^}]*(\})',
    rf'\g<1>{desired}\g<2>',
    text,
    count=1,
)
if count != 1:
    raise SystemExit('error: could not find exactly one \\bookversion definition in the LaTeX source')
open(tex_path, 'w', encoding='utf-8').write(new_text)

text = open(readme_path, encoding='utf-8').read()
new_text, count = re.subn(
    r'(\*\*Version:\*\* )`[^`]+`',
    rf'\g<1>`{display}`',
    text,
    count=1,
)
if count != 1:
    raise SystemExit('error: could not find exactly one **Version:** line in README.md')
open(readme_path, 'w', encoding='utf-8').write(new_text)
PY
}

check_version() {
  local value
  value="$(read_version)"
  split_version "$value"

  local tex_version
  tex_version="$(sed -n 's/^\\newcommand{\\bookversion}{\([^}]*\)}.*/\1/p' "$TEX_FILE" | head -n 1)"
  [[ "$tex_version" == "$value" ]] || {
    echo "error: VERSION mismatch: VERSION=$value, LaTeX \\bookversion=$tex_version" >&2
    exit 1
  }

  local expected_display="$value"
  [[ "$DRAFT" -eq 1 ]] && expected_display="$value (draft)"
  grep -Fq "**Version:** \`$expected_display\`" "$README_FILE" || {
    echo "error: README version does not match VERSION ($expected_display)" >&2
    exit 1
  }
  printf '%s\n' "$value"
}

bump_version() {
  local kind="${1:-}"
  local value
  value="$(read_version)"
  split_version "$value"

  case "$kind" in
    major)
      MAJOR=$((MAJOR + 1)); MINOR=0; PATCH=0 ;;
    minor)
      MINOR=$((MINOR + 1)); PATCH=0 ;;
    patch)
      PATCH=$((PATCH + 1)) ;;
    *)
      echo "error: bump requires major, minor, or patch" >&2
      usage
      exit 2
      ;;
  esac

  local new_value="$MAJOR.$MINOR.$PATCH"
  [[ "$DRAFT" -eq 1 ]] && new_value="$new_value-draft"
  printf '%s\n' "$new_value" > "$VERSION_FILE"
  sync_files "$new_value"
  printf '%s\n' "$new_value"
}

case "${1:-}" in
  check) check_version ;;
  print) read_version; printf '\n' ;;
  bump) bump_version "${2:-}" ;;
  -h|--help|help) usage; exit 0 ;;
  *)
    echo "error: unknown or missing command '${1:-}'" >&2
    usage
    exit 2
    ;;
esac

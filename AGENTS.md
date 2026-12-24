# Agent instructions — The Blind Mathematics Student

These instructions apply to any agent working in this repository.

## Versioning: mandatory procedure

The book uses `MAJOR.MINOR.PATCH` versions, with an optional `-draft`
suffix while a version is being prepared. The `VERSION` file is the single
source of truth. Its value must stay synchronised with `\bookversion` in
`the-blind-mathematics-student.tex` and with the **Version:** line in
`README.md`.

### Meaning of each number

- **Major — edition:** `1` is the first edition, ready for general
  consumption. `2` is reserved for the later, expanded edition with more
  contributors.
- **Minor — substantive change:** bump for expanding or removing a
  paragraph, adding/removing/reorganising sections or chapters, or any
  other change that materially alters content or meaning. Reset patch to 0.
- **Patch — correction:** bump for grammar, spelling, punctuation,
  formatting, broken links, typography, and other small corrections that do
  not materially alter content.

### Required workflow

1. Before committing a content change, determine whether it would need a
   patch, minor, or major bump once the intended released state is known.
2. Use the automation rather than editing version copies by hand:

   ```sh
   scripts/version.sh check
   scripts/version.sh bump patch    # small correction
   scripts/version.sh bump minor    # substantive change
   scripts/version.sh bump major    # new edition
   ```

   Equivalent Make targets are `make version-check`, `make bump-patch`,
   `make bump-minor`, and `make bump-major`.
3. Include the resulting `VERSION`, LaTeX, and README synchronisation in the
   same commit as the content change when practical and when the intended
   release status is clear.
4. Never invent a first release. The current draft remains
   `0.0.0-draft` until the author declares the book ready for consumption;
   only then should the author-directed release preparation remove `-draft`
   and set the completed version, currently planned as `1.0.0`.
5. A release tag must be `v` followed by the exact contents of `VERSION`
   after removing `-draft` (for example, `VERSION` = `1.0.0`, tag =
   `v1.0.0`). The release workflow enforces this. Never tag a `-draft`
   version.
6. Automation can validate formatting and synchronisation, but it cannot
   classify an editorial change. If the correct bump level is genuinely
   unclear, ask the author rather than guessing. If no bump is appropriate
   for a private/non-release formatting or tooling change, explain that in
   the commit message.

## Git identity

Before any commit, verify the configured identity in this repository with:

```sh
git config user.name
git config user.email
git var GIT_AUTHOR_IDENT
git var GIT_COMMITTER_IDENT
```

Commit under exactly that configured identity. Never invent, reconstruct,
or override the name or email with `-c user.name=...`, `-c user.email=...`,
`--author`, or `GIT_AUTHOR_*`/`GIT_COMMITTER_*` environment variables, and
never derive the values from `gh`, remotes, or prior commits. If either
value is missing, stop and ask the author to set it.

## Content integrity

- `AUTHOR PROMPT` blocks mark material only the author can supply from
  personal experience. Do not replace them with invented experience,
  timelines, prices, quotations, or factual claims.
- Every figure needs a written description for blind readers.
- Photographs must be properly licensed; record author, licence, and source
  in `figures/ATTRIBUTION.md`. Do not use generated images as photographs.
- Material for the planned second book belongs outside this repository in
  the author's personal notes, not in Book 1's appendix.

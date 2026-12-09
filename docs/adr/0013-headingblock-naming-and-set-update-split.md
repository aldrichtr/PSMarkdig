# 0013. `MarkdownHeadingBlock` naming: `*-MarkdownHeadingBlock` suffix; `Set-*`/`Update-*` split

- Status: Accepted
- Date: 2026-12-09
- Deciders: aldrichtr (via agent session)

## Context

[ADR-0007](0007-verb-and-naming-conventions.md) left two Heading-related questions open:

- Whether the Heading element's canonical noun is `MarkdownHeading` (as `AGENTS.md`'s own example read,
  `Select-MarkdownHeading`) or `MarkdownHeadingBlock` (matching the Markdig type name `HeadingBlock`, the
  pattern already used for `MarkdownYamlFrontMatterBlock`/`YamlFrontMatterBlock`).
- `Set-MarkdownHeading` modified a heading *in place* (partial level/text change) while being named `Set-`,
  which per `AGENTS.md` means "overwrite" - the same conflict as `Set-MarkdownYamlFrontMatterBlock`
  (genuinely overwrite) vs `Update-MarkdownYamlFrontMatterBlock` (in-place), but unresolved for Heading.

[ADR-0011](0011-setmarkdownheading-setext-and-document.md) separately proposed Setext→ATX conversion and
optional `-Document` for the same function; those remain open and are not addressed here.

## Decision

- **Canonical suffix is `HeadingBlock`.** All Heading element functions are `<Verb>-MarkdownHeadingBlock`,
  matching the Markdig type name (`Markdig.Syntax.HeadingBlock`), consistent with
  `MarkdownYamlFrontMatterBlock`. `AGENTS.md`'s conventions example is corrected to
  `Select-MarkdownHeadingBlock`.
- **`Set-MarkdownHeading` splits into two functions:**
  - `Update-MarkdownHeadingBlock` keeps the original in-place behavior (optional `-Level`/`-Text`, changes
    only what's given, leaves the rest untouched). No alias to the old `Set-MarkdownHeading` name is kept,
    per `AGENTS.md`'s "don't alias across verbs with different meaning" - the verb itself changed.
  - `Set-MarkdownHeadingBlock` is new: true overwrite semantics, both `-Level` and `-Text` mandatory,
    replacing the heading wholesale. Mirrors `Set-MarkdownYamlFrontMatterBlock`.
- Pure renames (`Select-MarkdownHeading` → `Select-MarkdownHeadingBlock`, `Add-MarkdownHeading` →
  `Add-MarkdownHeadingBlock`, `Remove-MarkdownHeading` → `Remove-MarkdownHeadingBlock`, `Format-HeadingText`
  → `ConvertFrom-MarkdownHeadingBlock`) keep `[Alias('<OldName>')]` since their verb semantics didn't
  change.
- `ConvertTo-MarkdownHeadingBlock` added (text/level → detached `HeadingBlock`), mirroring
  `ConvertTo-MarkdownYamlFrontMatterBlock`'s build-source-text-then-parse approach.

## Consequences

- `docs/ROADMAP.md`'s `MarkdownHeadingBlock` element row is now fully `[x]` (Select, Add, Update, Set,
  Remove, ConvertFrom, ConvertTo).
- `Set-MarkdownHeading` is a **breaking removal** (no alias); callers must switch to
  `Update-MarkdownHeadingBlock`.
- [ADR-0011](0011-setmarkdownheading-setext-and-document.md)'s Setext→ATX and optional-`-Document` proposals
  still apply, now to `Update-MarkdownHeadingBlock` - left open, tracked there.
- `ConvertFrom-MarkdownHeadingBlock` also fixed two latent bugs surfaced while rewriting it: `$headingText`
  no longer accumulates across pipeline items, and `-NoLink` appends instead of overwriting so surrounding
  text in a mixed heading isn't dropped. See
  [docs/history/2026-12-04-plan-mode-roadmap-review.md](../history/2026-12-04-plan-mode-roadmap-review.md)
  for the original findings.

## Alternatives considered

- Keep `MarkdownHeading` (no `Block` suffix) to match `AGENTS.md`'s original example verbatim - rejected,
  inconsistent with the `HeadingBlock` Markdig type and the `YamlFrontMatterBlock` precedent.
- Alias `Update-MarkdownHeadingBlock` back to `Set-MarkdownHeading` for compatibility - rejected per
  `AGENTS.md`'s explicit "don't alias across verbs with different meaning" rule, since `Set-*` now has a
  different (overwrite) meaning in this module.

## Notes

Implemented in PR #39 (`feat/heading-block`).

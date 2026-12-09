# 0011. `Update-MarkdownHeadingBlock`: Setext→ATX; optional `-Document`; `SetData`/`GetData`

- Status: Proposed (open **P1-4**)
- Date: 2026-12-06

## Context

`Update-MarkdownHeadingBlock` (renamed from `Set-MarkdownHeading`, see
[ADR-0013](0013-headingblock-naming-and-set-update-split.md)) `-Document` is **mandatory**, but
**`Modified`/`MarkModified` removed** ([ADR-0003](0003-minimal-markdigdocument.md)) so `$Document` isn't
needed to mark dirty. README example omits `-Document`. **Setext→ATX not implemented** for level ≥3:
`$Heading.Level`, `$Heading.HeaderCharCount=$Level`, but `IsSetext` not cleared, `HeaderChar` not set.
`Setext` headings are levels 1-2; level≥3 requires ATX.

## Decision (proposed)

- **Setext→ATX.** when `-Level` ≥3 on a Setext heading: `$Heading.IsSetext=$false`, set `HeaderChar`,
  `HeaderCharCount=$Level`. (Also for levels 1-2, normalize? at least level≥3.)
  `Update-MarkdownHeadingBlock`.
- **Make `-Document` optional** on node-level functions. `MarkdigDocument` constructor
  `$ast.SetData('PSMarkdig.Document',$this)`; resolve `GetData`, walk `Parent`; inlines
  `ContainerInline.ParentBlock`. `Update-MarkdownHeadingBlock`, `Add-MarkdownHeadingBlock`,
  `Remove-MarkdownHeadingBlock`, YAML `*-MarkdownYamlFrontMatterBlock`, ...
- **Fix stale comments** "mark dirty." (Done - see
  [ADR-0013](0013-headingblock-naming-and-set-update-split.md).)
- **README** `Update-MarkdownHeadingBlock -Document $doc`. (Done.)

## Consequences

Open. `-Document` currently required. `Set-*` vs `Update-*` split resolved in
[ADR-0013](0013-headingblock-naming-and-set-update-split.md); Setext→ATX and optional-`-Document` remain
open here.

## Notes

P1-4. `docs/ROADMAP.md`.

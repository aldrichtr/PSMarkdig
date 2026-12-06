# 0011. `Set-MarkdownHeading`: Setext→ATX; optional `-Document`; `SetData`/`GetData`

- Status: Proposed (open **P1-4**)
- Date: 2026-12-06

## Context

`Set-MarkdownHeading -Document` is **mandatory**, but **`Modified`/`MarkModified` removed** ([ADR-0003](0003-minimal-markdigdocument.md))
so `$Document` isn't needed to mark dirty; comment says "mark dirty." README example omits `-Document`. **Setext→ATX
not implemented** for level ≥3: `$Heading.Level`, `$Heading.HeaderCharCount=$Level`, but `IsSetext` not cleared,
`HeaderChar` not set. `Setext` headings are levels 1-2; level≥3 requires ATX. 

## Decision (proposed)

- **Setext→ATX.** when `-Level` ≥3 on a Setext heading: `$Heading.IsSetext=$false`, set `HeaderChar`, `HeaderCharCount=$Level`. 
  (Also for levels 1-2, normalize? at least level≥3.) `Set-MarkdownHeading`. 
- **Make `-Document` optional** on node-level functions. `MarkdigDocument` constructor `$ast.SetData('PSMarkdig.Document',$this)`;
  resolve `GetData`, walk `Parent`; inlines `ContainerInline.ParentBlock`. `Set-MarkdownHeading`, `Add-MarkdownHeading`,
  `Remove-MarkdownHeading`, YAML `*-MarkdownYamlFrontMatterBlock`, ... 
- **Fix stale comments** "mark dirty." 
- **README** `Set-MarkdownHeading -Document $doc`. 

## Consequences

Open. `-Document` currently required. `Set-*` vs `Update-*` rename separate. 

## Notes

P1-4. `docs/ROADMAP.md`. 

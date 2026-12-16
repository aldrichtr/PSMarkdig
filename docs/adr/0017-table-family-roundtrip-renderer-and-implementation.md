# 0017. Custom Roundtrip renderer for GFM pipe tables, and the table-family implementation decisions

- Status: Accepted
- Date: 2026-12-15
- Deciders: aldrichtr (via agent session)

## Context

Markdig's pipe-table extension (`Markdig.Extensions.Tables`) ships parsers and Normalize/Html renderers for
`Table`/`TableRow`/`TableCell`, but **no `RoundtripObjectRenderer` for any of the three**.
`Markdig.Renderers.Roundtrip.RoundtripRenderer`'s constructor never registers one, so a parsed `Table` falls
through `RendererBase.Write`'s generic `IsContainerBlock` fallback - the same fallback that produces correct
output for ordinary containers - and is flattened to bare cell text with no pipes, no row/column structure,
no alignment. `Write-MarkdownElement`/`Export-Markdown` (the module's only roundtrip-rendering surface) could
not round-trip a table at all before this Group existed.

Implementing the `MarkdownTable`/`MarkdownTableRow`/`MarkdownTableCell` Groups (`docs/ROADMAP.md`) therefore
required writing that missing renderer first, before any of the 21 functions in the three Groups could be
verified by round-tripping through `Write-MarkdownElement` (the project's standard verification path for
every other Group). `Table`, `TableRow`, and `TableCell` are all `ContainerBlock` (`IList<Block>`/
`IEnumerable`), so [ADR-0015](0015-markdigelement-wrapper-for-enumerable-elements.md)'s `MarkdigElement`
wrapper applies to all three from the start - no comma-wrap-and-later-retrofit detour like
`MarkdownListBlock`/`MarkdownListItemBlock` took under [ADR-0014](0014-comma-wrap-enumerable-single-matches.md).

## Decision

### Custom Roundtrip renderer (Option A: write one, as real project source)

Added `source/PSMarkdig/classes/MarkdigTableRoundtripRenderer.ps1`, two classes:

- `MarkdigTableRoundtripRenderer : RoundtripObjectRenderer[Table]` - modeled on Markdig's own
  `NormalizeTableRenderer` (pipe/alignment/row logic), adapted to the Roundtrip renderer's
  `Write`/`WriteLine`/`RenderLinesBefore`/`RenderLinesAfter` API. Writes each row's cells via
  `$renderer.WriteLeafInline($cellBlock)` directly (a pipe-table cell can only ever contain one
  `ParagraphBlock`'s worth of inline content - no multi-line blocks are legal inside a GFM table cell), and
  writes the header separator row's alignment markers (`:---`, `---:`, `:---:`) from
  `Table.ColumnDefinitions[i].Alignment`.
- `MarkdigTableParagraphRoundtripRenderer : RoundtripObjectRenderer[ParagraphBlock]` - compensates for a
  parser artifact: `PipeTableParser.PostProcess` leaves a "table-adjacent" paragraph (either fully consumed
  into the table, or holding real leading text immediately followed by the table) with a trailing
  `LineBreakInline` that is the parser's own row-end delimiter, not a real line break, plus sometimes
  misattributed `LinesAfter` trivia. Detects that shape and (a) skips writing only that synthetic trailing
  inline, (b) defers the paragraph's `LinesAfter` trivia to `MarkdigTableRoundtripRenderer`, which renders it
  once the table itself has been written.

Both are registered in `Write-MarkdownElement.ps1`, inserted ahead of the default renderers
(`$rr.ObjectRenderers.Insert(0, ...)`), the same pattern already used for
`Extensions.Yaml.YamlFrontMatterRoundtripRenderer`.

### Direct AST construction, not reparse-and-splice, for Add-/Set-/ConvertTo-

Unlike `ListBlock`/`ListItemBlock` (where direct construction was found to render incorrectly, forcing
`Add-MarkdownListBlock`/`Set-MarkdownListBlock`/`ConvertTo-MarkdownListBlock` to build markdown source text
and reparse it), **direct construction of `Table`/`TableRow`/`TableCell` via `[TableRow]::new()` /
`[TableCell]::new()` renders correctly** through the renderer above - confirmed empirically for: a
brand-new table built entirely by hand (including `ColumnDefinitions`/alignment); appending or inserting a
`TableRow` into an existing parsed `Table`; appending a `TableCell` into an existing `TableRow`; and
`.Remove()` on an existing row or cell.

This split the implementation strategy by Group:

- **`MarkdownTable`** (`Add-`/`Set-`/`ConvertTo-MarkdownTableBlock`) still **reparses generated source**
  (via the new private helper `New-MarkdownTableSource.ps1`), for consistency with the `ListBlock` family's
  established pattern at the whole-table level and because it is the simplest way to get
  `ColumnDefinitions`/alignment populated correctly from a single header-separator row, without duplicating
  the parser's own separator-row logic in PowerShell.
- **`MarkdownTableRow`** and **`MarkdownTableCell`** (`Add-`/`Set-`/`ConvertTo-` for both) use **direct
  construction** - `[TableRow]::new()`/`[TableCell]::new()` plus one `ParagraphBlock`/`ContainerInline`/
  `LiteralInline` per cell - since a single row or cell has no separator row of its own to parse, and direct
  construction is simpler and already confirmed renderer-correct at this granularity.
- `Update-MarkdownTable(Row/Cell)Block` always mutates the existing AST in place (alignment on
  `ColumnDefinitions`, cell text via `.Clear()` + rebuild, `IsHeader` toggle) - never reparses - matching
  `Update-*`'s "partial merge" semantics (`AGENTS.md`) at every level.

### `TableColumnDefinition`/alignment scope

Column alignment (`TableColumnDefinition.Alignment`, a nullable `TableColumnAlign` enum: `Left`/`Center`/
`Right`) is **implemented, not deferred**: exposed as `-Alignment` on `Add-`/`Set-`/`ConvertTo-
MarkdownTableBlock` (array, column order) and on `Update-MarkdownTableBlock` (array, or a single value with
`-ColumnIndex`); read back via `ConvertFrom-MarkdownTableBlock`'s `Alignment` property (one entry per
column, `$null` for no explicit alignment).

`TableColumnDefinition.Width` and the internal, non-settable `SeparatorDashCount` are **not** round-tripped
or exposed - see "Documented renderer limitations" below.

### `TableCell.ColumnIndex` computed from position

Markdig's pipe-table parser leaves every `TableCell.ColumnIndex` at its constructor default of `-1` - it is
never populated during parsing (confirmed on real parsed tables, not just a hypothetical). `Select-
MarkdownTableCellBlock` computes and stamps the real value (`$row.IndexOf($cell)`) onto every cell it
returns, before any other function in this family (or an external caller) sees it. This is the single place
`ColumnIndex` gets corrected; every other function (`ConvertFrom-MarkdownTableCellBlock`,
`Update-`/`Set-MarkdownTableCellBlock`) reads it back assuming it is already correct, rather than
recomputing it independently.

### `TableCell.ColumnSpan`/`RowSpan` are AST-only

`TableCell.ColumnSpan`/`RowSpan` are real, settable properties, exposed on `Set-`/`ConvertTo-
MarkdownTableCellBlock` (`Update-` intentionally omits them, keeping it a pure "change the text" operation -
see its `.DESCRIPTION`). They are **not** paired with any renderer support, because GFM pipe-table markdown
itself has no source syntax for a merged/spanning cell at all (unlike HTML tables' `colspan`/`rowspan`
attributes) - setting them changes what `Select-`/`ConvertFrom-` read back on the AST, but the rendered
output is unaffected; this is a markdown-format limitation, not a renderer gap.

## Consequences

- All 21 functions across `MarkdownTable`/`MarkdownTableRow`/`MarkdownTableCell` verify correctly through
  `Write-MarkdownElement`/round-trip, the same way every other Group in this project does - the renderer gap
  this ADR closes was a hard prerequisite, not an optional nice-to-have.
- `Table`/`TableRow`/`TableCell` join `MarkdownListBlock`/`MarkdownListItemBlock` as `MarkdigElement`-wrapped
  Groups from day one; no ADR-0014-style comma-wrap detour was needed for any of the 21 functions.
- The `Add-`/`Set-`/`ConvertTo-` implementation split (reparse at the `Table` level, direct construction at
  the `TableRow`/`TableCell` level) is intentionally asymmetric with the `ListBlock` family (which reparses
  at every level, including `ListItemBlock`). This is correct for *this* family given the empirical renderer
  behavior, but means a future reader comparing the two families should not assume one pattern generalizes
  to the other - each Group's renderer-correctness must be (and was) verified independently before choosing
  reparse vs. direct construction.
- `New-MarkdownTableSource.ps1` (private, `source/PSMarkdig/private/Element/`) is shared by `Add-`/`Set-`/
  `ConvertTo-MarkdownTableBlock`; it escapes literal `|` characters in header/cell text (`\|`) so they survive
  the reparse as content rather than becoming new column boundaries.

## Documented renderer limitations (accepted, not fixed)

All four are genuine data-loss in Markdig's own AST (confirmed via live inspection, not renderer bugs to
chase further), inherited from the parser rather than introduced by this renderer:

1. **Column width / separator dash count is not round-tripped.** `TableColumnDefinition.Width` is not
   populated by the parser unless `PipeTableOptions.InferColumnWidthsFromSeparator` is set (off by default,
   and not turned on by this module); `SeparatorDashCount` is internal and non-settable regardless. The
   renderer always emits a plain 3-dash separator per alignment (`---`, `:---`, `---:`, `:---:`), same as a
   freshly typed table, whatever the original had.
2. **Row-separator newlines inside a table are always a bare `\n`, never the document's real line ending.**
   `PipeTableParser.PostProcess` inserts synthetic `LineBreakInline`s to delimit rows while building the
   table, then removes every one of them (`tableState.EndOfLines`, each `.Remove()`d) once cells are built.
   Neither `Table` nor `TableRow` exposes a `NewLine` property that records the original character(s) -
   confirmed both are always `Markdig.Helpers.NewLine.None`, even with `TrackTrivia` enabled. There is no
   surviving data to round-trip from. A CRLF document therefore round-trips everything except the newlines
   *inside* a table (its own `TextRendererBase.Writer.NewLine` is hardcoded to `"\n"` for every bare
   `WriteLine()` call across the whole Roundtrip renderer family, so this is consistent with existing
   behavior elsewhere, not a new inconsistency).
3. **A table nested two-or-more-blocks deep inside a `ListItemBlock` loses that item's left margin on every
   row after the first.** E.g. `"- item\n\n  | A | B |\n  | --- |..."` round-trips with the `"  "` margin
   stripped from every row but the first. Not a renderer bug: the Roundtrip `ListRenderer` pushes exactly one
   `PushIndent(string[])` entry for the item's margin, and every multi-line `LeafBlock` type that round-trips
   correctly inside a list item does so because *that* block independently tracks its own per-line leading
   trivia (`ParagraphBlock` bakes continuation-line whitespace into its `LiteralInline` content directly;
   `CodeBlock` rebuilds a per-line indent array from `CodeBlockLines[i].TriviaBefore`). `Table`/`TableRow`/
   `TableCell` have no per-row trivia anywhere in the AST (confirmed empty, same root cause as #2) - there is
   nothing to re-indent from. `QuoteBlock` is the only container that nests a table cleanly, because
   `QuoteBlock.QuoteLines` independently tracks a per-physical-line `">"` marker across the whole blockquote
   run, a mechanism pipe tables have no equivalent of. Fixing this would require Markdig itself to track
   per-row leading trivia on `TableRow`; out of scope here. A table at the top level, inside a `QuoteBlock`,
   or as a `ListItemBlock`'s only/first block all round-trip correctly today.
4. **No trailing newline is round-tripped.** The renderer always appends a final `WriteLine()` after the last
   row, even when the original source had no trailing newline after the table.

## Alternatives considered

- **Option B: fall back to Markdig's `NormalizeRenderer` output for tables, losing roundtrip fidelity for
  everything else in the document around the table.** Rejected - would have made every other Group's
  roundtrip guarantee conditional on "no table present in the document," unacceptable given tables can appear
  anywhere.
- **Reparse-and-splice for `TableRow`/`TableCell` too, mirroring the `ListBlock` family exactly.** Rejected
  in favor of direct construction once empirically confirmed correct at that granularity (see Decision) -
  reparsing a single row/cell through a full markdown parse pass for no renderer-correctness benefit would
  have been unnecessary complexity.
- **Deferring alignment (`-Alignment`) as a backlog follow-up instead of implementing it now.** Rejected -
  alignment is clearly supported by both the parser and this renderer (confirmed via direct testing before
  any function was written), so deferring it would have silently dropped a real, already-working capability
  rather than a genuine gap.

## Notes

- `Markdig.Syntax.Block` has no `NextSibling` property (that is `Inline`-only) - both renderer classes find
  the next/previous sibling block via `Parent.IndexOf(block) +/- 1`, reused from the equivalent pattern in
  `YamlFrontMatterRoundtripRenderer`'s surrounding code.
- A PowerShell **function** (not class method) returning a newly constructed `ContainerBlock`-derived value
  (`TableRow`, `TableCell`) must `return ,$value` (comma-wrap) or the pipeline unrolls it before the caller's
  `.Add()` runs, producing `MethodInvocationException: "Cannot add this block as it is already attached to
  another container (block.Parent != null)"` - this project's existing `MarkdigElement`-wrapping avoids ever
  hitting this directly (the wrapper itself is never enumerable), but it re-surfaced inside helper/scratch
  code during this session's construction experiments and is worth restating per
  [ADR-0014](0014-comma-wrap-enumerable-single-matches.md): the comma-wrap idiom still applies to *any* bare
  `ContainerBlock`-derived return, `MarkdigElement` or not. Inside a PowerShell **class method** with a typed
  return (as in both renderer classes above), do **not** comma-wrap; a typed method return is a single
  strongly-typed assignment, not a pipeline emission point.
- `RoundtripRenderer.Write` has both a `StringSlice`-by-value and a `ref StringSlice` overload, which
  PowerShell's method binder cannot disambiguate ("Multiple ambiguous overloads"). Both renderer classes call
  a shared `WriteNonEmpty`/`.ToString()`-first helper to dodge this - see the `.NOTES` on
  `MarkdigTableParagraphRoundtripRenderer::WriteNonEmpty` in `MarkdigTableRoundtripRenderer.ps1` for the full
  reasoning (guards against `Write(string)`'s unconditional `WriteIndent()` re-emitting an active
  `PushIndent` scope for an empty slice).
- PowerShell 7 preloads `Markdig.Signed`, a differently-strong-named build of the same assembly; all testing
  for this family was done through `Import-Module PSMarkdig` + `Import-Markdown`/`Write-MarkdownElement`
  exclusively (never a bare `Add-Type`/`New-Object` against a type loaded from the wrong assembly identity),
  per the caution already recorded for prior Groups.
- See [ADR-0015](0015-markdigelement-wrapper-for-enumerable-elements.md) for why `Table`/`TableRow`/
  `TableCell` are wrapped in `MarkdigElement` rather than passed/returned as raw Markdig objects, and
  [ADR-0002](0002-pin-single-markdig-load-once.md) for the single-assembly-load policy referenced above.

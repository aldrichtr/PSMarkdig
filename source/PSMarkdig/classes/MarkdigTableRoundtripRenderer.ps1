
using namespace Markdig.Helpers
using namespace Markdig.Renderers
using namespace Markdig.Renderers.Roundtrip
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines
using namespace Markdig.Extensions.Tables

class MarkdigTableParagraphRoundtripRenderer : RoundtripObjectRenderer[ParagraphBlock] {
  <#
  .SYNOPSIS
    Roundtrip renderer for ParagraphBlock that compensates for the pipe-table parser's
    "table-adjacent" paragraph - the paragraph that either precedes, or is entirely consumed
    into, a following Table.
  .DESCRIPTION
    PipeTableParser.PostProcess (see Markdig source) builds a Table out of a ParagraphBlock's
    inline tree, then either replaces that paragraph outright (the paragraph held nothing but
    the table) or, when the table was preceded by real text on the same paragraph (e.g.
    "Some text\n| Header |"), keeps the paragraph - with the real text - and inserts the Table
    as the next block. In both cases the paragraph that remains in the tree still ends with one
    extra LineBreakInline: the delimiter the table parser used to find the end of the last row,
    which does not correspond to a real blank-line/line-break in the source. Two problems follow
    from rendering this paragraph with the default Roundtrip ParagraphRenderer unchanged:

    1. Writing that trailing LineBreakInline emits an extra, unwanted line break right before
       the table (visible even when the paragraph has real leading text, since WriteLeafInline
       writes every inline in the chain, not just the real content).
    2. Any LinesAfter trivia attached to this paragraph (e.g. the blank line that visually sits
       between the table and whatever follows it) is - because of how the parser spliced the
       table in - actually the trivia for AFTER the table, not after this paragraph. Rendering
       it here, before the Table is written, misplaces it.

    This renderer detects the "table-adjacent" shape - a paragraph whose Inline chain's last
    node is a LineBreakInline, immediately followed by a Table - and (a) skips writing only that
    last LineBreakInline, writing every other inline normally, and (b) leaves the paragraph's
    LinesAfter trivia for MarkdigTableRoundtripRenderer to render once the table itself has been
    written (see IsTableAdjacentParagraph/GetPreviousSiblingBlock there). A paragraph with no
    following Table renders exactly as the default
    Markdig.Renderers.Roundtrip.ParagraphRenderer would.
  .NOTES
    Block (unlike Inline) has no NextSibling property - that's an Inline-only concept - so
    finding the following block means asking the paragraph's own Parent container for the block
    right after it (Parent.IndexOf(obj) + 1). ContainerBlock implements IEnumerable, so a script
    function returning one of its items on the pipeline would need the unary comma operator to
    avoid unrolling it (see MarkdigElement.ps1) - but a PowerShell class method's typed `return`
    is a single strongly-typed value assignment, not a pipeline output point, so the comma
    operator must NOT be used here: wrapping the result in an array would fail to convert back
    to the declared [MarkdownObject] return type.
  #>
  static [MarkdownObject] GetNextSiblingBlock([Block]$block) {
    $parent = $block.Parent
    if ($null -eq $parent) { return $null }
    $index = $parent.IndexOf($block)
    if ($index -lt 0 -or ($index + 1) -ge $parent.Count) { return $null }
    return $parent[$index + 1]
  }

  # Shared with MarkdigTableRoundtripRenderer: true when $obj's trailing LineBreakInline is the
  # pipe-table parser's row-end delimiter rather than a real line break - i.e. $obj is either the
  # "ghost" paragraph fully consumed by a Table, or a paragraph with real text immediately
  # followed by one.
  static [bool] IsTableAdjacentParagraph([ParagraphBlock]$obj, [MarkdownObject]$next) {
    $lastInline = if ($null -ne $obj.Inline) { $obj.Inline.LastChild } else { $null }
    return ($null -ne $lastInline) -and ($lastInline -is [LineBreakInline]) -and ($next -is [Table])
  }

  # Shared with MarkdigTableRoundtripRenderer: writes a StringSlice's text only when non-empty.
  # RoundtripRenderer.Write has both a StringSlice-by-value and a ref-StringSlice overload, which
  # PowerShell's method binder cannot disambiguate ("Multiple ambiguous overloads"); calling
  # .ToString() first to dodge that resolves cleanly to Write(string), but Write(string)
  # unconditionally calls WriteIndent() even for an empty string, while Write(StringSlice) and
  # Write(ReadOnlySpan<char>) (what the default ParagraphRenderer uses, via the implicit
  # StringSlice->ReadOnlySpan<char> AsSpan() call) only do so when the slice is non-empty. Passing
  # an empty TriviaBefore through Write(string) therefore re-emits the active PushIndent (e.g. a
  # ListItemBlock's "  " margin) a second time for every table/table-adjacent paragraph with no
  # leading trivia, corrupting output. Guarding on IsEmpty here reproduces the span overload's
  # behavior using only the unambiguous Write(string) overload.
  static [void] WriteNonEmpty([RoundtripRenderer]$renderer, [StringSlice]$slice) {
    if (-not $slice.IsEmpty) {
      $renderer.Write($slice.ToString())
    }
  }

  [void] Write([RoundtripRenderer]$renderer, [ParagraphBlock]$obj) {
    $next = [MarkdigTableParagraphRoundtripRenderer]::GetNextSiblingBlock($obj)
    $isTableAdjacent = [MarkdigTableParagraphRoundtripRenderer]::IsTableAdjacentParagraph($obj, $next)
    $lastInline = if ($isTableAdjacent) { $obj.Inline.LastChild } else { $null }

    $renderer.RenderLinesBefore($obj)
    [MarkdigTableParagraphRoundtripRenderer]::WriteNonEmpty($renderer, $obj.TriviaBefore)

    $inline = $obj.Inline.FirstChild
    while ($null -ne $inline) {
      if ($inline -ne $lastInline) {
        $renderer.Write($inline)
      }
      $inline = $inline.NextSibling
    }

    # When table-adjacent, any LinesAfter trivia is rendered by MarkdigTableRoundtripRenderer
    # once the following Table has been written - see that class's Write method.
    if (-not $isTableAdjacent) {
      $renderer.RenderLinesAfter($obj)
    }
  }
}

class MarkdigTableRoundtripRenderer : RoundtripObjectRenderer[Table] {
  <#
  .SYNOPSIS
    Roundtrip renderer for Markdig.Extensions.Tables.Table (GFM pipe tables).
  .DESCRIPTION
    Markdig ships Normalize and Html renderers for Table (see NormalizeTableRenderer,
    HtmlTableRenderer) but no Roundtrip renderer - RoundtripRenderer's constructor does not
    register one (see Markdig.Renderers.Roundtrip.RoundtripRenderer), so a parsed table falls
    through RendererBase.Write's IsContainerBlock fallback and is flattened to bare cell text
    with no pipes/structure. This renderer fills that gap, modeled on NormalizeTableRenderer's
    pipe/alignment/row logic, adapted to the Roundtrip renderer's Write/WriteLine API.

    Also renders the LinesAfter trivia of the preceding "table-adjacent" paragraph, if any - see
    MarkdigTableParagraphRoundtripRenderer's DESCRIPTION for why that trivia belongs here rather
    than on the paragraph itself.

    Registered by Write-MarkdownElement ahead of the default renderers, the same way the
    existing YamlFrontMatterRoundtripRenderer insert is wired - see ADR-0017 (table rendering
    gap) and ADR-0015 (MarkdigElement wrapper for Table/TableRow/TableCell).
  .NOTES
    Column alignment comes from Table.ColumnDefinitions[i].Alignment, populated by the parser
    from the header separator row (e.g. `:---`, `---:`, `:---:`). Width is not round-tripped -
    Markdig's own pipe-table parser does not infer or preserve column width from the dash count
    unless InferColumnWidthsFromSeparator is set (off by default; see PipeTableOptions) - so this
    renderer always emits a plain 3-dash separator per alignment, same as a freshly-typed table.

    Row-separator newlines are NOT round-tripped either, for a structural reason rather than an
    options one: PipeTableParser.PostProcess inserts a synthetic LineBreakInline to mark the end
    of a row while building the table (so row/column detection has a line terminator to find even
    for a trailing row with no explicit line break), then removes every one of those line-ending
    inlines from the tree once cells are built (`tableState.EndOfLines`, each `.Remove()`d).
    Neither Table nor TableRow exposes a NewLine property that records what the original
    character(s) were - confirmed both are always Markdig.Helpers.NewLine.None, even with
    TrackTrivia enabled. There is simply no surviving data to round-trip from, independent of any
    pipeline option. This renderer always emits "\n" between rows - the same convention
    TextRendererBase already applies to every other bare WriteLine() call in the Roundtrip
    renderers (its Writer.NewLine is hardcoded to "\n"; see TextRendererBase.Writer). A document
    using CRLF throughout will therefore round-trip everything except the newlines inside a
    table - a documented limitation, not a bug to chase further.

    A table nested two or more rows deep inside a ListItemBlock loses that list item's left
    margin on every row after the first (e.g. "- item\n\n  | A | B |\n  | --- |..." round-trips
    with the "  " margin stripped from every row). This is a second, independent data-loss
    limitation, not a renderer bug: Markdig's Roundtrip ListRenderer pushes exactly one
    PushIndent(string[]) entry for the item's margin, and every multi-line LeafBlock type that
    round-trips correctly inside a list item does so because THAT block tracks its own per-line
    leading trivia independently of the list item (ParagraphBlock bakes continuation-line leading
    whitespace into its LiteralInline content directly; CodeBlock rebuilds a per-line indent array
    from CodeBlockLines[i].TriviaBefore - see CodeBlockRenderer). Table/TableRow/TableCell have no
    such per-row trivia anywhere in the AST (confirmed empty on every row/cell, same as the
    newline case above) - there is nothing to re-indent from. QuoteBlock is the only container
    that nests tables cleanly because QuoteBlock.QuoteLines independently tracks a per-physical-
    line ">" marker across the whole blockquote run, a mechanism pipe tables have no equivalent
    of. Fixing this would require Markdig itself to track per-row leading trivia on TableRow, so
    it is out of scope for this renderer; a table immediately at the top level, inside a
    QuoteBlock, or as a ListItemBlock's only/first block all round-trip correctly today.
  #>
  static [MarkdownObject] GetPreviousSiblingBlock([Block]$block) {
    $parent = $block.Parent
    if ($null -eq $parent) { return $null }
    $index = $parent.IndexOf($block)
    if ($index -le 0) { return $null }
    return $parent[$index - 1]
  }

  [void] Write([RoundtripRenderer]$renderer, [Table]$obj) {
    $renderer.RenderLinesBefore($obj)
    # See MarkdigTableParagraphRoundtripRenderer.WriteNonEmpty for why TriviaBefore must be
    # guarded rather than written via Write(string) unconditionally.
    [MarkdigTableParagraphRoundtripRenderer]::WriteNonEmpty($renderer, $obj.TriviaBefore)

    $isFirstRow = $true
    foreach ($row in $obj) {
      if (-not $isFirstRow) { $renderer.WriteLine() }
      $isFirstRow = $false

      $renderer.Write('|')
      foreach ($cell in $row) {
        $renderer.Write(' ')
        # Write the cell's inline content directly rather than dispatching $cell through the
        # default block-rendering pipeline (WriteChildren -> ParagraphRenderer): GFM table cells
        # can only ever contain a single ParagraphBlock's worth of inline content (no multi-line
        # blocks are allowed inside a pipe-table cell), and ParagraphRenderer's RenderLinesAfter
        # unconditionally sets previousWasLine = true even when there is no trivia to render -
        # which, inside an active PushIndent scope (table nested in a QuoteBlock/ListItemBlock),
        # makes the NEXT Write() call re-emit the indent (e.g. "> ") mid-row, corrupting output.
        foreach ($cellBlock in $cell) {
          if ($cellBlock -is [LeafBlock]) {
            $renderer.WriteLeafInline($cellBlock)
          }
        }
        $renderer.Write(' |')
      }

      if ($row.IsHeader) {
        $renderer.WriteLine()
        $renderer.Write('|')
        for ($i = 0; $i -lt $row.Count; $i++) {
          $align = if ($i -lt $obj.ColumnDefinitions.Count) { $obj.ColumnDefinitions[$i].Alignment } else { $null }
          $renderer.Write(' ')
          if ($align -eq [TableColumnAlign]::Left -or $align -eq [TableColumnAlign]::Center) {
            $renderer.Write(':')
          }
          $renderer.Write('---')
          if ($align -eq [TableColumnAlign]::Right -or $align -eq [TableColumnAlign]::Center) {
            $renderer.Write(':')
          }
          $renderer.Write(' |')
        }
      }
    }

    $renderer.WriteLine()

    $previous = [MarkdigTableRoundtripRenderer]::GetPreviousSiblingBlock($obj)
    if ($previous -is [ParagraphBlock] -and
        [MarkdigTableParagraphRoundtripRenderer]::IsTableAdjacentParagraph($previous, $obj)) {
      $renderer.RenderLinesAfter($previous)
    }

    $renderer.RenderLinesAfter($obj)
  }
}

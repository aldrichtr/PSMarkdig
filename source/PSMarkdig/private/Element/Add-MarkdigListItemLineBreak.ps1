
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines
using namespace Markdig.Helpers

function Add-MarkdigListItemLineBreak {
  <#
  .SYNOPSIS
    Ensure a list item's paragraph ends with a hard line break inline.
  .DESCRIPTION
    Markdig's RoundtripRenderer relies on every ListItemBlock that is not the
    very last line of the document ending its paragraph content with an
    explicit LineBreakInline. This is a no-op if the paragraph already ends
    with one.
  #>
  [CmdletBinding()]
  param(
    [Parameter(
      Mandatory,
      Position = 0
    )]
    [ListItemBlock]$ListItem
  )
  process {
    $paragraph = $ListItem[0]
    if ($null -eq $paragraph -or $paragraph -isnot [ParagraphBlock]) { return }
    if ($null -eq $paragraph.Inline) { return }
    if ($paragraph.Inline.LastChild -is [LineBreakInline]) { return }

    $lineBreak = [LineBreakInline]::new()
    $lineBreak.NewLine = [NewLine]::LineFeed
    [void]$paragraph.Inline.AppendChild($lineBreak)
  }
}

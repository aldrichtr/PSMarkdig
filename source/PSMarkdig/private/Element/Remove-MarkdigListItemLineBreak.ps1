
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines

function Remove-MarkdigListItemLineBreak {
  <#
  .SYNOPSIS
    Strip a trailing hard line break inline from a list item's paragraph, if present.
  .DESCRIPTION
    The inverse of Add-MarkdigListItemLineBreak. A list item that is the last
    item in its list must NOT end its paragraph with a LineBreakInline, or the
    RoundtripRenderer emits a trailing blank line. This is a no-op if the
    paragraph has no trailing LineBreakInline.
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
    if ($paragraph.Inline.LastChild -isnot [LineBreakInline]) { return }

    [void]$paragraph.Inline.LastChild.Remove()
  }
}

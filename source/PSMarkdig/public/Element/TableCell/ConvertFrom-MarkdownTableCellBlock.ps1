
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines

function ConvertFrom-MarkdownTableCellBlock {
  <#
  .SYNOPSIS
    Convert a table cell into plain text (and its position/span metadata).
  .DESCRIPTION
    Converts a TableCell's inline content into plain text the same way
    ConvertFrom-MarkdownTableBlock/ConvertFrom-MarkdownTableRowBlock do (recreating
    markdown link syntax unless -NoLink is given, recursing into any ContainerInline
    rather than reading its Content property directly - see
    ConvertFrom-MarkdownListBlock's DESCRIPTION for why). Returns a [PSCustomObject]
    by default; -AsHashtable returns a [hashtable] instead (see the "Return objects
    or hashtables" idiom).

    ColumnIndex is read directly from the cell (see Select-MarkdownTableCellBlock's
    DESCRIPTION for how/when it gets computed - the parser itself always leaves it
    -1); this function does not recompute it.
  .EXAMPLE
    $doc | Select-MarkdownTableCellBlock -ColumnIndex 0 | ConvertFrom-MarkdownTableCellBlock

  .EXAMPLE
    $doc | Select-MarkdownTableCellBlock | ConvertFrom-MarkdownTableCellBlock -AsHashtable -NoLink
  #>
  [CmdletBinding()]
  param(
    # The TableCell (wrapped in a MarkdigElement, see ADR-0015) to convert
    [Parameter(
      ValueFromPipeline
    )]
    [MarkdigElement]$Cell,

    # Return the link text only, without recreating markdown link syntax
    [Parameter()]
    [switch]$NoLink,

    # Return a hashtable instead of a PSCustomObject
    [Parameter()]
    [switch]$AsHashtable
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"

    # Recursively renders an inline chain (e.g. a ParagraphBlock's .Inline) to plain
    # text. Any ContainerInline (EmphasisInline, LinkInline, ...) is recursed into
    # rather than read via its own .Content - see ConvertFrom-MarkdownListBlock.
    function Convert-InlineChainToText {
      param(
        [Inline]$Inline,
        [switch]$NoLink
      )
      $text = ''
      $child = $Inline.FirstChild
      while ($null -ne $child) {
        if ($child -is [LinkInline]) {
          $linkText = Convert-InlineChainToText -Inline $child -NoLink:$NoLink
          if ($NoLink) {
            $text += $linkText
          } else {
            $text += ( -join ('[', $linkText, '](', $child.Url, ')'))
          }
        } elseif ($child -is [ContainerInline]) {
          $text += Convert-InlineChainToText -Inline $child -NoLink:$NoLink
        } elseif ($child -is [LineBreakInline]) {
          # Trailing hard line break added for roundtrip rendering; not part of the text
        } else {
          $text += $child.Content.ToString()
        }
        $child = $child.NextSibling
      }
      $text
    }
  }
  process {
    $cellBlock = $Cell.Element
    $paragraph = $cellBlock[0]
    $text = if ($null -ne $paragraph -and $paragraph -is [ParagraphBlock] -and $null -ne $paragraph.Inline) {
      Convert-InlineChainToText -Inline $paragraph.Inline -NoLink:$NoLink
    } else {
      ''
    }

    $cellInfo = @{
      Text        = $text
      ColumnIndex = $cellBlock.ColumnIndex
      ColumnSpan  = $cellBlock.ColumnSpan
      RowSpan     = $cellBlock.RowSpan
    }

    if ($AsHashtable) {
      $cellInfo
    } else {
      $cellInfo['PSTypeName'] = 'PSMarkdig.TableCellInfo'
      [PSCustomObject]$cellInfo
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

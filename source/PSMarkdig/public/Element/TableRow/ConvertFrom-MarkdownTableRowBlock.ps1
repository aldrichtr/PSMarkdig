
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines
using namespace Markdig.Extensions.Tables

function ConvertFrom-MarkdownTableRowBlock {
  <#
  .SYNOPSIS
    Convert a table row into plain data describing its cell text.
  .DESCRIPTION
    Walks a TableRow's cells, converting each cell's inline content into plain text
    the same way ConvertFrom-MarkdownTableBlock does (recreating markdown link syntax
    unless -NoLink is given, recursing into any ContainerInline rather than reading
    its Content property directly - see ConvertFrom-MarkdownListBlock's DESCRIPTION
    for why). Returns a [PSCustomObject] by default; -AsHashtable returns a
    [hashtable] instead (see the "Return objects or hashtables" idiom).
  .EXAMPLE
    $doc | Select-MarkdownTableRowBlock -Header | ConvertFrom-MarkdownTableRowBlock

  .EXAMPLE
    $doc | Select-MarkdownTableRowBlock -DataRow | ConvertFrom-MarkdownTableRowBlock -AsHashtable -NoLink
  #>
  [CmdletBinding()]
  param(
    # The TableRow (wrapped in a MarkdigElement, see ADR-0015) to convert
    [Parameter(
      ValueFromPipeline
    )]
    [MarkdigElement]$Row,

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

    function Convert-CellToText {
      param(
        [TableCell]$Cell,
        [switch]$NoLink
      )
      $paragraph = $Cell[0]
      if ($null -ne $paragraph -and $paragraph -is [ParagraphBlock] -and $null -ne $paragraph.Inline) {
        Convert-InlineChainToText -Inline $paragraph.Inline -NoLink:$NoLink
      } else {
        ''
      }
    }
  }
  process {
    $rowBlock = $Row.Element

    $cells = @(foreach ($cell in $rowBlock) {
        Convert-CellToText -Cell $cell -NoLink:$NoLink
      })

    $rowInfo = @{
      IsHeader = $rowBlock.IsHeader
      Cells    = $cells
    }

    if ($AsHashtable) {
      $rowInfo
    } else {
      $rowInfo['PSTypeName'] = 'PSMarkdig.TableRowInfo'
      [PSCustomObject]$rowInfo
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

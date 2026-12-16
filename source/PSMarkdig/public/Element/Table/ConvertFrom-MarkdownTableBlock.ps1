
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines
using namespace Markdig.Extensions.Tables

function ConvertFrom-MarkdownTableBlock {
  <#
  .SYNOPSIS
    Convert a table block into plain data describing its headers, rows, and alignment.
  .DESCRIPTION
    Walks a Table's rows and cells, converting each cell's inline content into plain
    text the same way ConvertFrom-MarkdownListBlock does (recreating markdown link
    syntax unless -NoLink is given, recursing into any ContainerInline rather than
    reading its Content property directly - see ConvertFrom-MarkdownListBlock's
    DESCRIPTION for why). Returns a [PSCustomObject] by default; -AsHashtable returns a
    [hashtable] instead (see the "Return objects or hashtables" idiom).

    Headers come from the first row (IsHeader = $true); every other row is returned
    under Rows, each as an array of cell text in column order. Alignment is read from
    Table.ColumnDefinitions, one entry per column ('Left'/'Center'/'Right'/$null).
  .EXAMPLE
    $doc | Select-MarkdownTableBlock | ConvertFrom-MarkdownTableBlock

  .EXAMPLE
    $doc | Select-MarkdownTableBlock | ConvertFrom-MarkdownTableBlock -AsHashtable -NoLink
  #>
  [CmdletBinding()]
  param(
    # The Table (wrapped in a MarkdigElement, see ADR-0015) to convert
    [Parameter(
      ValueFromPipeline
    )]
    [MarkdigElement]$Table,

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
    $tableBlock = $Table.Element

    $headers = @()
    # Accumulate with a typed list rather than `$rows = foreach (...) { , @(...) }` -
    # when the table has exactly one data row, PowerShell's foreach-as-expression
    # unwraps that single comma-wrapped row array instead of keeping it nested,
    # silently flattening Rows from [string[][]] to [string[]].
    $rowList = [System.Collections.Generic.List[object]]::new()
    foreach ($row in $tableBlock) {
      $cellText = @(foreach ($cell in $row) {
          Convert-CellToText -Cell $cell -NoLink:$NoLink
        })
      if ($row.IsHeader) {
        $headers = $cellText
        continue
      }
      $rowList.Add($cellText)
    }
    $rows = $rowList.ToArray()

    $alignment = foreach ($def in $tableBlock.ColumnDefinitions) {
      if ($null -eq $def.Alignment) { $null } else { $def.Alignment.ToString() }
    }

    $tableInfo = @{
      Headers   = $headers
      Rows      = @($rows)
      Alignment = @($alignment)
    }

    if ($AsHashtable) {
      $tableInfo
    } else {
      $tableInfo['PSTypeName'] = 'PSMarkdig.TableInfo'
      [PSCustomObject]$tableInfo
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

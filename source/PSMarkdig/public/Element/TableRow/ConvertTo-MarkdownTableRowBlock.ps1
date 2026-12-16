
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines
using namespace Markdig.Extensions.Tables

function ConvertTo-MarkdownTableRowBlock {
  <#
  .SYNOPSIS
    Convert cell text into a detached table row block.
  .DESCRIPTION
    Builds a new Markdig.Extensions.Tables.TableRow/TableCell directly from -Cells
    (the same construction Add-MarkdownTableRowBlock uses - direct construction of
    Table/TableRow/TableCell renders correctly, unlike ListBlock/ListItemBlock; see
    the ADR for the table family) and returns it wrapped in a [MarkdigElement] (see
    ADR-0015). The returned row is not attached to any Table - use
    Add-MarkdownTableRowBlock to insert it into one, or splice it into a Table's AST
    directly.
  .EXAMPLE
    PS> $row = ConvertTo-MarkdownTableRowBlock -Cells 'Alice', '30'

  .EXAMPLE
    PS> $row = ConvertTo-MarkdownTableRowBlock -Cells 'Name', 'Age' -Header
  #>
  [CmdletBinding()]
  [OutputType([MarkdigElement])]
  param(
    # The row's cell text, in column order
    [Parameter(
      Mandatory,
      Position = 0
    )]
    [string[]]$Cells,

    # Mark the new row as a header row
    [Parameter()]
    [switch]$Header
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $newRow = [TableRow]::new()
    $newRow.IsHeader = [bool]$Header
    foreach ($text in $Cells) {
      $cell = [TableCell]::new()
      $para = [ParagraphBlock]::new()
      $inline = [ContainerInline]::new()
      [void]$inline.AppendChild([LiteralInline]::new($text))
      $para.Inline = $inline
      [void]$cell.Add($para)
      [void]$newRow.Add($cell)
    }

    # Detached - there is no owning Table or MarkdigDocument for this row, so
    # Document is $null (see ADR-0015).
    [MarkdigElement]::new($newRow, $null)
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

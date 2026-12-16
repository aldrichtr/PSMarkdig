
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines
using namespace Markdig.Extensions.Tables

function ConvertTo-MarkdownTableCellBlock {
  <#
  .SYNOPSIS
    Convert text into a detached table cell block.
  .DESCRIPTION
    Builds a new Markdig.Extensions.Tables.TableCell directly from -Text (the same
    construction Add-MarkdownTableCellBlock uses - direct construction of
    Table/TableRow/TableCell renders correctly, unlike ListBlock/ListItemBlock; see
    the ADR for the table family) and returns it wrapped in a [MarkdigElement] (see
    ADR-0015). The returned cell is not attached to any TableRow - use
    Add-MarkdownTableCellBlock to insert it into one, or splice it into a TableRow's
    AST directly.
  .EXAMPLE
    PS> $cell = ConvertTo-MarkdownTableCellBlock -Text 'Alice'

  .EXAMPLE
    PS> $cell = ConvertTo-MarkdownTableCellBlock -Text 'Spans two columns' -ColumnSpan 2
  #>
  [CmdletBinding()]
  [OutputType([MarkdigElement])]
  param(
    # The cell's text
    [Parameter(
      Mandatory,
      Position = 0
    )]
    [string]$Text,

    # The new cell's column span
    [Parameter()]
    [int]$ColumnSpan = 1,

    # The new cell's row span
    [Parameter()]
    [int]$RowSpan = 1
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $newCell = [TableCell]::new()
    $newCell.ColumnSpan = $ColumnSpan
    $newCell.RowSpan = $RowSpan
    $para = [ParagraphBlock]::new()
    $inline = [ContainerInline]::new()
    [void]$inline.AppendChild([LiteralInline]::new($Text))
    $para.Inline = $inline
    [void]$newCell.Add($para)

    # Detached - there is no owning TableRow or MarkdigDocument for this cell, so
    # Document is $null (see ADR-0015).
    [MarkdigElement]::new($newCell, $null)
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

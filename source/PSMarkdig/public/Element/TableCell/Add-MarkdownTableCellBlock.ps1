
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines
using namespace Markdig.Extensions.Tables

function Add-MarkdownTableCellBlock {
  <#
  .SYNOPSIS
    Add a new cell to an existing table row.
  .DESCRIPTION
    Builds a new Markdig.Extensions.Tables.TableCell directly (unlike the ListBlock
    family, direct construction of Table/TableRow/TableCell renders correctly through
    the custom Roundtrip renderer - see the ADR for the table family) and inserts it
    into the given TableRow at the given position.

    The new cell is a single ParagraphBlock containing one LiteralInline with the
    given text. ColumnIndex is left for Select-MarkdownTableCellBlock to compute from
    position (see its .DESCRIPTION); it is not stamped here.
  .EXAMPLE
    $row | Add-MarkdownTableCellBlock -Text 'New Cell'
    # Appends a cell at the end of the row

  .EXAMPLE
    $row | Add-MarkdownTableCellBlock -Text 'Inserted' -Position 0
    # Inserts a cell at the very beginning of the row
  #>
  [Alias('Add-MarkdownTableCell')]
  [CmdletBinding(
    SupportsShouldProcess
  )]
  [OutputType([MarkdigElement])]
  param(
    # The TableRow to add the cell to, wrapped in a MarkdigElement (see ADR-0015)
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$Row,

    # The new cell's text
    [Parameter(Mandatory)]
    [string]$Text,

    # Position (0-based cell/column index) to insert the new cell.
    # -1 or omitting appends at the end.
    [Parameter()]
    [int]$Position = -1,

    # Pass through the new TableCell on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $rowBlock = $Row.Element

    $resolvedPosition = $Position
    if ($resolvedPosition -lt 0 -or $resolvedPosition -gt $rowBlock.Count) {
      $resolvedPosition = $rowBlock.Count
    }
    $isAppend = ($resolvedPosition -eq $rowBlock.Count)

    $newCell = [TableCell]::new()
    $para = [ParagraphBlock]::new()
    $inline = [ContainerInline]::new()
    [void]$inline.AppendChild([LiteralInline]::new($Text))
    $para.Inline = $inline
    [void]$newCell.Add($para)

    $description = "cell '$Text' at position $(if ($isAppend) { 'end' } else { $resolvedPosition })"
    if ($PSCmdlet.ShouldProcess($description, 'Add table cell')) {
      if ($isAppend) {
        [void]$rowBlock.Add($newCell)
      } else {
        [void]$rowBlock.Insert($resolvedPosition, $newCell)
      }

      # Grow the owning Table's ColumnDefinitions to cover a row wider than any
      # seen so far - see the equivalent guard in Add-MarkdownTableRowBlock.
      $tableBlock = $rowBlock.Parent
      if ($null -ne $tableBlock) {
        while ($tableBlock.ColumnDefinitions.Count -lt $rowBlock.Count) {
          $tableBlock.ColumnDefinitions.Add([TableColumnDefinition]::new())
        }
      }

      Write-Debug "Added table cell '$Text' at position $(if ($isAppend) { 'end' } else { $resolvedPosition })"

      if ($PassThru) {
        [MarkdigElement]::new($newCell, $Row.Document)
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

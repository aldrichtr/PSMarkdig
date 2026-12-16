
using namespace Markdig.Extensions.Tables

function Remove-MarkdownTableCellBlock {
  <#
  .SYNOPSIS
    Remove a cell from the row it belongs to.
  .DESCRIPTION
    Removes the specified TableCell from its owning TableRow using Markdig's
    built-in Remove() helper, which handles parent/child ownership correctly.
    Accepts the cell wrapped in a [MarkdigElement] (see ADR-0015), e.g. from
    Select-MarkdownTableCellBlock - this makes piping a captured variable safe,
    unlike piping a raw TableCell (which is itself IEnumerable and would unroll at
    the pipe operator before this function ever saw it).

    Removing a cell makes its row narrower than other rows in the table; this
    function does not rebalance column counts or ColumnDefinitions.
  .EXAMPLE
    $doc | Select-MarkdownTableCellBlock -ColumnIndex 2 | Remove-MarkdownTableCellBlock
    # Remove the third cell from every row in the document
  #>
  [Alias('Remove-MarkdownTableCell')]
  [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
  param(
    # The TableCell to remove, wrapped in a MarkdigElement
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$Cell
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $cellBlock = $Cell.Element
    $description = "cell at line $($cellBlock.Line), column index $($cellBlock.ColumnIndex)"

    if ($PSCmdlet.ShouldProcess($description, 'Remove table cell')) {
      Write-Debug "Removing table cell: $description"
      # Markdig's Block.Remove() handles parent/child cleanup
      $cellBlock.Remove()
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

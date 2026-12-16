
using namespace Markdig.Extensions.Tables

function Remove-MarkdownTableRowBlock {
  <#
  .SYNOPSIS
    Remove a row from the table it belongs to.
  .DESCRIPTION
    Removes the specified TableRow from its owning Table using Markdig's built-in
    Remove() helper, which handles parent/child ownership correctly. Accepts the row
    wrapped in a [MarkdigElement] (see ADR-0015), e.g. from Select-MarkdownTableRowBlock
    - this makes piping a captured variable safe, unlike piping a raw TableRow (which
    is itself IEnumerable and would unroll at the pipe operator before this function
    ever saw it).
  .EXAMPLE
    $doc | Select-MarkdownTableRowBlock -DataRow | Remove-MarkdownTableRowBlock
    # Remove every data (non-header) row from every table in the document
  #>
  [Alias('Remove-MarkdownTableRow')]
  [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
  param(
    # The TableRow to remove, wrapped in a MarkdigElement
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$Row
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $rowBlock = $Row.Element
    $description = "row of $($rowBlock.Count) cell(s) at line $($rowBlock.Line)"

    if ($PSCmdlet.ShouldProcess($description, 'Remove table row')) {
      Write-Debug "Removing table row: $description"
      # Markdig's Block.Remove() handles parent/child cleanup
      $rowBlock.Remove()
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

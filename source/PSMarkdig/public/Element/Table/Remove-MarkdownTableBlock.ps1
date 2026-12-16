
using namespace Markdig.Extensions.Tables

function Remove-MarkdownTableBlock {
  <#
  .SYNOPSIS
    Remove a table from the document AST.
  .DESCRIPTION
    Removes the specified Table from its parent container using Markdig's
    built-in Remove() helper, which handles parent/child ownership correctly.
    Accepts the Table wrapped in a [MarkdigElement] (see ADR-0015), e.g. from
    Select-MarkdownTableBlock - this makes piping a captured variable safe, unlike
    piping a raw Table (which is itself IEnumerable and would unroll at the pipe
    operator before this function ever saw it).
  .EXAMPLE
    $doc | Select-MarkdownTableBlock | Remove-MarkdownTableBlock
    # Remove every table from the document
  #>
  [Alias('Remove-MarkdownTable')]
  [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
  param(
    # The Table to remove, wrapped in a MarkdigElement
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$Table
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $tableBlock = $Table.Element
    $description = "table of $($tableBlock.Count) row(s) at line $($tableBlock.Line)"

    if ($PSCmdlet.ShouldProcess($description, 'Remove table')) {
      Write-Debug "Removing table: $description"
      # Markdig's Block.Remove() handles parent/child cleanup
      $tableBlock.Remove()
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

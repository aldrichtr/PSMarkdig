
using namespace Markdig.Syntax

function Remove-MarkdownListBlock {
  <#
  .SYNOPSIS
    Remove a list from the document AST.
  .DESCRIPTION
    Removes the specified ListBlock from its parent container using Markdig's
    built-in Remove() helper, which handles parent/child ownership correctly.
    Accepts the ListBlock wrapped in a [MarkdigElement] (see ADR-0015), e.g. from
    Select-MarkdownListBlock - this makes piping a captured variable safe, unlike
    piping a raw ListBlock (which is itself IEnumerable and would unroll at the pipe
    operator before this function ever saw it).
  .EXAMPLE
    $doc | Select-MarkdownListBlock | Remove-MarkdownListBlock
    # Remove every list from the document
  #>
  [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
  param(
    # The ListBlock to remove, wrapped in a MarkdigElement
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$List
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $listBlock = $List.Element
    $description = "list of $($listBlock.Count) item(s) at line $($listBlock.Line)"

    if ($PSCmdlet.ShouldProcess($description, 'Remove list')) {
      Write-Debug "Removing list: $description"
      # Markdig's Block.Remove() handles parent/child cleanup
      $listBlock.Remove()
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

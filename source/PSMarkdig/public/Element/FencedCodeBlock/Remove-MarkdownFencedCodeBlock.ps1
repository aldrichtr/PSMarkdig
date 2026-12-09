
using namespace Markdig.Syntax

function Remove-MarkdownFencedCodeBlock {
  <#
  .SYNOPSIS
    Remove a fenced code block from the document AST.
  .DESCRIPTION
    Removes the specified FencedCodeBlock from its parent container using Markdig's
    built-in Remove() helper, which handles parent/child ownership correctly.

  .EXAMPLE
    $doc | Select-MarkdownFencedCodeBlock -Language python | Remove-MarkdownFencedCodeBlock -Document $doc
    # Remove all python fenced code blocks from the document
  #>
  [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
  param(
    # The FencedCodeBlock to remove
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [FencedCodeBlock]$FencedCodeBlock,

    # The MarkdigDocument that contains this fenced code block (needed to mark dirty)
    [Parameter(Mandatory)]
    [MarkdigDocument]$Document
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $infoText = if ([string]::IsNullOrEmpty($FencedCodeBlock.Info)) { '<none>' } else { $FencedCodeBlock.Info }
    $description = "Fenced code block '$infoText' at line $($FencedCodeBlock.Line)"

    if ($PSCmdlet.ShouldProcess($description, 'Remove fenced code block')) {
      Write-Debug "Removing fenced code block: $description"
      # Markdig's Block.Remove() handles parent/child cleanup
      $FencedCodeBlock.Remove()
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

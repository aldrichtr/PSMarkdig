
using namespace Markdig.Syntax

function Remove-MarkdownParagraphBlock {
  <#
  .SYNOPSIS
    Remove a paragraph from the document AST.
  .DESCRIPTION
    Removes the specified ParagraphBlock from its parent container using
    Markdig's built-in Remove() helper, which handles parent/child ownership
    correctly.

  .EXAMPLE
    $doc | Select-MarkdownParagraphBlock | Select-Object -First 1 | Remove-MarkdownParagraphBlock -Document $doc
    # Remove the first paragraph from the document
  #>
  [Alias('Remove-MarkdownParagraph')]
  [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
  param(
    # The ParagraphBlock to remove
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [ParagraphBlock]$Paragraph,

    # The MarkdigDocument that contains this paragraph (needed to mark dirty)
    [Parameter(Mandatory)]
    [MarkdigDocument]$Document
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $inlineText = if ($null -ne $Paragraph.Inline) {
      $Paragraph.Inline.ToString()
    } else { '<empty>' }
    $description = "Paragraph '$inlineText' at line $($Paragraph.Line)"

    if ($PSCmdlet.ShouldProcess($description, 'Remove paragraph')) {
      Write-Debug "Removing paragraph: $description"
      # Markdig's Block.Remove() handles parent/child cleanup
      $Paragraph.Remove()
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

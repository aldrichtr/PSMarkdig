
using namespace Markdig.Syntax

function Select-MarkdownParagraphBlock {
  <#
  .SYNOPSIS
    Get paragraph blocks from a parsed markdown document.
  .DESCRIPTION
    Returns ParagraphBlock elements from the AST. Accepts a [MarkdigDocument]
    wrapper or raw [MarkdownDocument] on the pipeline. ParagraphBlock is a
    LeafBlock (not enumerable), so it is returned as the raw Markdig type,
    matching Select-MarkdownHeadingBlock rather than the [MarkdigElement]
    wrapper used for enumerable types like ListBlock/ListItemBlock.
  .EXAMPLE
    $doc | Select-MarkdownParagraphBlock
    # Returns all paragraphs in the document
  #>
  [Alias('Select-MarkdownParagraph')]
  [CmdletBinding()]
  param(
    # The MarkdigDocument wrapper or raw MarkdownDocument
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [object]$Element
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    # Unwrap if we received a MarkdigDocument wrapper
    if ($Element -is [MarkdigDocument]) {
      $mdDoc = $Element.Ast
    } elseif ($Element -is [MarkdownDocument]) {
      $mdDoc = $Element
    } else {
      throw "Element must be a [MarkdigDocument] or [Markdig.Syntax.MarkdownDocument]. Got: $($Element.GetType().FullName)"
    }

    Select-MarkdigDescendant -Element $mdDoc -Type 'Markdig.Syntax.ParagraphBlock'
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

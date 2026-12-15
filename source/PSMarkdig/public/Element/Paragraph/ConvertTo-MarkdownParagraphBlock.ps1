
using namespace Markdig.Syntax

function ConvertTo-MarkdownParagraphBlock {
  <#
  .SYNOPSIS
    Convert text into a detached paragraph block.
  .DESCRIPTION
    Parses the given text as a paragraph and returns the resulting detached
    Markdig.Syntax.ParagraphBlock. The returned block is not attached to any
    document - use Add-MarkdownParagraphBlock to insert it into one, or
    splice it into an AST directly.
  .EXAMPLE
    PS> $paragraph = 'New paragraph text.' | ConvertTo-MarkdownParagraphBlock
  #>
  [CmdletBinding()]
  [OutputType([Markdig.Syntax.ParagraphBlock])]
  param(
    # The paragraph text
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [string]$Text,

    # An existing MarkdigDocument to use for the pipeline and context.
    # When omitted, a default pipeline is used.
    [Parameter()]
    [MarkdigDocument]$Document
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $newDocSource = $Text

    try {
      $options = @{ Content = $newDocSource }
      if ($Document) {
        $options['Pipeline'] = $Document.Pipeline
        $options['Context'] = $Document.Context
      }
      $newDoc = ConvertTo-MarkdigObject @options
      Remove-Variable 'options'
    } catch {
      $PSCmdlet.ThrowTerminatingError($PSItem)
    }

    if ($null -ne $newDoc) {
      try {
        $newParagraph = $newDoc | Select-MarkdownParagraphBlock | Select-Object -First 1
      } catch {
        $PSCmdlet.ThrowTerminatingError($PSItem)
      }

      if ($null -ne $newParagraph) {
        $null = $newDoc.Ast.Remove($newParagraph)
        $newParagraph
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

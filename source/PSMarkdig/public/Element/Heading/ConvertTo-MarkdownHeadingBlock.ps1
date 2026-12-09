
using namespace Markdig.Syntax

function ConvertTo-MarkdownHeadingBlock {
  <#
  .SYNOPSIS
    Convert text into a detached heading block.
  .DESCRIPTION
    Builds an ATX heading from the given text and level, parses it, and returns the
    resulting detached Markdig.Syntax.HeadingBlock. The returned block is not attached
    to any document - use Add-MarkdownHeadingBlock to insert it into one, or splice it
    into an AST directly.
  .EXAMPLE
    PS> $heading = 'New Section' | ConvertTo-MarkdownHeadingBlock -Level 2
  #>
  [CmdletBinding()]
  [OutputType([Markdig.Syntax.HeadingBlock])]
  param(
    # The heading text
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [string]$Text,

    # The heading level (1-6)
    [Parameter()]
    [ValidateRange(1, 6)]
    [int]$Level = 1,

    # An existing MarkdigDocument to use for the pipeline and context.
    # When omitted, a default pipeline is used.
    [Parameter()]
    [MarkdigDocument]$Document
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $newDocSource = ('#' * $Level) + ' ' + $Text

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
        $newHeading = $newDoc | Select-MarkdownHeadingBlock | Select-Object -First 1
      } catch {
        $PSCmdlet.ThrowTerminatingError($PSItem)
      }

      if ($null -ne $newHeading) {
        $null = $newDoc.Ast.Remove($newHeading)
        $newHeading
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

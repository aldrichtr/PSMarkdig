
using namespace Markdig.Syntax

function Select-MarkdownFencedCodeBlock {
  <#
  .SYNOPSIS
    Get fenced code blocks from a parsed markdown document.
  .DESCRIPTION
    Returns FencedCodeBlock elements from the AST, optionally filtered by language (the
    fence's info string) and/or trimmed with selection parameters. Accepts a [MarkdigDocument]
    wrapper or raw [MarkdownDocument] on the pipeline.
  .EXAMPLE
    $doc | Select-MarkdownFencedCodeBlock
    # Returns all fenced code blocks

  .EXAMPLE
    $doc | Select-MarkdownFencedCodeBlock -Language powershell
    # Returns only fenced code blocks whose info string is 'powershell'

  .EXAMPLE
    $doc | Select-MarkdownFencedCodeBlock -First 2
    # Returns the first two fenced code blocks
  #>
  [Alias('Select-FencedCodeBlock')]
  [CmdletBinding()]
  param(
    # The MarkdigDocument wrapper or raw MarkdownDocument
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [object]$Element,

    # Filter by the fence's language (info string)
    [Parameter()]
    [string[]]$Language,

    # The number of objects to select from the beginning of the collection of code blocks
    [Parameter(
    )]
    [Int32]$First,

    # The number of objects to select from the end of the collection of code blocks
    [Parameter(
    )]
    [Int32]$Last,

    # The number of objects to skip from the beginning of the selection
    [Parameter(
    )]
    [Int32]$Skip,

    # The number of objects to skip from the end of the selection
    [Parameter(
    )]
    [Int32]$SkipLast,

    # Select code blocks from the collection by their indexes
    [Parameter(
    )]
    [Int32[]]$Index,

    # Skip code blocks from the collection by their indexes
    [Parameter(
    )]
    [Int32[]]$SkipIndex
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

    $blocks = Select-MarkdigDescendant -Element $mdDoc -Type 'Markdig.Syntax.FencedCodeBlock'

    if ($PSBoundParameters.ContainsKey('Language')) {
      $blocks = @($blocks) | Where-Object { $_.Info -in $Language }
    }

    $selectKeys = @('First', 'Last', 'Skip', 'SkipLast', 'Index', 'SkipIndex') |
      Where-Object { $PSBoundParameters.ContainsKey($_) }

    if ($selectKeys.Count -gt 0) {
      $selectOptions = @{}
      foreach ($key in $selectKeys) {
        $selectOptions[$key] = $PSBoundParameters[$key]
      }
      $blocks | Select-Object @selectOptions
    } else {
      $blocks
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

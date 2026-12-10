
using namespace Markdig.Helpers

function ConvertTo-MarkdownFencedCodeBlock {
  <#
  .SYNOPSIS
    Convert code text into a detached fenced code block.
  .DESCRIPTION
    Builds a fenced code block from the given code and optional language, parses
    it, and returns the resulting detached Markdig.Syntax.FencedCodeBlock. The
    returned block is not attached to any document - use
    Add-MarkdownFencedCodeBlock to insert it into one, or splice it into an AST
    directly.
  .EXAMPLE
    PS> $block = 'Get-Process' | ConvertTo-MarkdownFencedCodeBlock -Language powershell
  #>
  [CmdletBinding()]
  [OutputType([Markdig.Syntax.FencedCodeBlock])]
  param(
    # The code content of the fenced code block
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [string]$Code,

    # The fence's info string (typically the language name)
    [Parameter()]
    [string]$Language,

    # An existing MarkdigDocument to use for the pipeline and context.
    # When omitted, a default pipeline is used.
    [Parameter()]
    [MarkdigDocument]$Document
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $nl = if ($Document) {
      switch ((Get-MarkdownLineEnding $Document)) {
        ([NewLine]::CarriageReturnLineFeed) { "`r`n" }
        ([NewLine]::CarriageReturn)         { "`r" }
        default                            { "`n" }
      }
    } else {
      "`n"
    }

    $fence = '```'
    $newDocSource = (@(
        "$fence$Language",
        $Code,
        $fence
      ) -join $nl)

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
        $newBlock = $newDoc | Select-MarkdownFencedCodeBlock | Select-Object -First 1
      } catch {
        $PSCmdlet.ThrowTerminatingError($PSItem)
      }

      if ($null -ne $newBlock) {
        $null = $newDoc.Ast.Remove($newBlock)
        $newBlock
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

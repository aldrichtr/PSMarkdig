
using namespace Markdig.Helpers

function Set-MarkdownFencedCodeBlock {
  <#
  .SYNOPSIS
    Overwrite an existing fenced code block's code content and language.
  .DESCRIPTION
    Replaces both the code content and the language (info string) of an
    existing FencedCodeBlock in the AST wholesale. Unlike
    Update-MarkdownFencedCodeBlock (which changes only the parameters given
    and leaves the rest untouched), both -Code and -Language are required
    here, matching Set-* overwrite semantics (see AGENTS.md).

    Internally the new code/language is parsed as a small fenced code block
    using the document's own pipeline/context, and the resulting Info,
    UnescapedInfo, and Lines are copied onto the existing block so the
    RoundtripRenderer produces well-formed output.

  .EXAMPLE
    $doc | Select-MarkdownFencedCodeBlock -Language python | Select-Object -First 1 | Set-MarkdownFencedCodeBlock -Code 'print(2)' -Language python3 -Document $doc
    # Replace the first python fenced code block's code and language
  #>
  [CmdletBinding(SupportsShouldProcess)]
  param(
    # The FencedCodeBlock to overwrite
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [Markdig.Syntax.FencedCodeBlock]$FencedCodeBlock,

    # The MarkdigDocument that contains this fenced code block
    [Parameter(Mandatory)]
    [MarkdigDocument]$Document,

    # The new code content
    [Parameter(Mandatory)]
    [string]$Code,

    # The new info string (typically the language name)
    [Parameter(Mandatory)]
    [string]$Language,

    # Pass through the FencedCodeBlock on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $nl = switch ((Get-MarkdownLineEnding $Document)) {
      ([NewLine]::CarriageReturnLineFeed) { "`r`n" }
      ([NewLine]::CarriageReturn)         { "`r" }
      default                            { "`n" }
    }

    $fence = '```'
    $newDocSource = (@(
        "$fence$Language",
        $Code,
        $fence
      ) -join $nl)

    try {
      $options = @{
        Content  = $newDocSource
        Pipeline = $Document.Pipeline
        Context  = $Document.Context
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
        $description = "Fenced code block at line $($FencedCodeBlock.Line)"
        if ($PSCmdlet.ShouldProcess($description, 'Set fenced code block')) {
          Write-Debug "Setting fenced code block code to '$Code' and language to '$Language'"
          $FencedCodeBlock.Info = $newBlock.Info
          $FencedCodeBlock.UnescapedInfo = $newBlock.UnescapedInfo
          $FencedCodeBlock.Lines = $newBlock.Lines
        }
      }
    }

    if ($PassThru) {
      $FencedCodeBlock
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

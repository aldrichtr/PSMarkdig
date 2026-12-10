
using namespace Markdig.Helpers

function Update-MarkdownFencedCodeBlock {
  <#
  .SYNOPSIS
    Modify an existing fenced code block's code content and/or language.
  .DESCRIPTION
    Changes the code content and/or info string (language) of an existing
    FencedCodeBlock in the AST, leaving anything not specified untouched.
    Accepts a FencedCodeBlock from the pipeline (e.g., from
    Select-MarkdownFencedCodeBlock) and a reference to the parent MarkdigDocument.

    Internally the new code/language is parsed as a small fenced code block using
    the document's own pipeline/context, and the resulting Info, UnescapedInfo, and
    Lines are copied onto the existing block so the RoundtripRenderer produces
    well-formed output.

  .EXAMPLE
    $doc | Select-MarkdownFencedCodeBlock -Language python | Select-Object -First 1 | Update-MarkdownFencedCodeBlock -Code 'print(2)' -Document $doc
    # Change the code content of the first python fenced code block

  .EXAMPLE
    $doc | Select-MarkdownFencedCodeBlock -Language python | Update-MarkdownFencedCodeBlock -Language python3 -Document $doc
    # Re-tag all python fenced code blocks as python3
  #>
  [CmdletBinding(SupportsShouldProcess)]
  param(
    # The FencedCodeBlock to modify
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [Markdig.Syntax.FencedCodeBlock]$FencedCodeBlock,

    # The MarkdigDocument that contains this fenced code block
    [Parameter(Mandatory)]
    [MarkdigDocument]$Document,

    # New code content
    [Parameter()]
    [string]$Code,

    # New info string (typically the language name)
    [Parameter()]
    [string]$Language,

    # Pass through the FencedCodeBlock on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    if (-not ($PSBoundParameters.ContainsKey('Code') -or $PSBoundParameters.ContainsKey('Language'))) {
      Write-Debug 'Neither -Code nor -Language was given; nothing to update'
      if ($PassThru) {
        $FencedCodeBlock
      }
      return
    }

    $newCode = if ($PSBoundParameters.ContainsKey('Code')) { $Code } else { $FencedCodeBlock.Lines.ToString() }
    $newLanguage = if ($PSBoundParameters.ContainsKey('Language')) { $Language } else { $FencedCodeBlock.Info }

    $nl = switch ((Get-MarkdownLineEnding $Document)) {
      ([NewLine]::CarriageReturnLineFeed) { "`r`n" }
      ([NewLine]::CarriageReturn)         { "`r" }
      default                            { "`n" }
    }

    $fence = '```'
    $newDocSource = (@(
        "$fence$newLanguage",
        $newCode,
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
        if ($PSCmdlet.ShouldProcess($description, 'Modify fenced code block')) {
          Write-Debug "Updating fenced code block: $description"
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

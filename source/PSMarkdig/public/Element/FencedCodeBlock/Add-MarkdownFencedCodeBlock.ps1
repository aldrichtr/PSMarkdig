
using namespace Markdig.Helpers

function Add-MarkdownFencedCodeBlock {
  <#
  .SYNOPSIS
    Add a new fenced code block to a parsed markdown document.
  .DESCRIPTION
    Builds a fenced code block from the given code and optional language, parses it,
    and inserts the resulting Markdig.Syntax.FencedCodeBlock into the document AST at
    the given position.
  .EXAMPLE
    $doc | Add-MarkdownFencedCodeBlock -Code 'Get-Process' -Language powershell
    # Appends a fenced code block at the end of the document

  .EXAMPLE
    $doc | Add-MarkdownFencedCodeBlock -Code 'print(1)' -Language python -Position 0
    # Inserts the fenced code block at the very beginning
  #>
  [CmdletBinding(
    SupportsShouldProcess
  )]
  param(
    # The MarkdigDocument wrapper to modify
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigDocument]$Document,

    # The code content of the fenced code block
    [Parameter(Mandatory)]
    [string]$Code,

    # The fence's info string (typically the language name)
    [Parameter()]
    [string]$Language,

    # Position (0-based block index) to insert the fenced code block.
    # -1 or omitting appends at the end.
    [Parameter()]
    [int]$Position = -1,

    # Pass through the MarkdigDocument on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $lineEnding = Get-MarkdownLineEnding $Document
    $nl = switch ($lineEnding) {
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
        $description = "Fenced code block '$Language' at position $(if ($Position -lt 0) { 'end' } else { $Position })"
        if ($PSCmdlet.ShouldProcess($description, 'Add fenced code block')) {
          $null = $newDoc.Ast.Remove($newBlock)

          # Add a blank line before the block (unless it's at position 0)
          if ($Position -ne 0 -and $Document.Ast.Count -gt 0) {
            $newBlock.LinesBefore = [System.Collections.Generic.List[StringSlice]]::new()
            $newBlock.LinesBefore.Add([StringSlice]::new('', $lineEnding))
          }

          # Ensure the block's own trailing newline matches the document (the parsed
          # snippet has nothing after its closing fence, so NewLine may be None).
          if ($newBlock.NewLine -eq [NewLine]::None) {
            $newBlock.NewLine = $lineEnding
          }

          if ($Position -lt 0 -or $Position -ge $Document.Ast.Count) {
            $Document.Ast.Add($newBlock)
          } else {
            $Document.Ast.Insert($Position, $newBlock)
          }

          Write-Debug "Added fenced code block '$Language' at position $(if ($Position -lt 0) { 'end' } else { $Position })"

          if ($PassThru) {
            $Document
          }
        }
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

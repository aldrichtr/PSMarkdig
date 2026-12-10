
function ConvertFrom-MarkdownFencedCodeBlock {
  <#
  .SYNOPSIS
    Convert a fenced code block into its code content.
  .DESCRIPTION
    Returns the code content of a FencedCodeBlock as a plain string. With
    -AsObject, returns a [PSCustomObject] with Language and Code properties
    instead, capturing both the fence's info string (language) and its code.
  .EXAMPLE
    $codeBlock | ConvertFrom-MarkdownFencedCodeBlock

  .EXAMPLE
    $codeBlock | ConvertFrom-MarkdownFencedCodeBlock -AsObject
  #>
  [CmdletBinding()]
  param(
    [Parameter(
      ValueFromPipeline
    )]
    [Markdig.Syntax.FencedCodeBlock]$FencedCodeBlock,

    # Return a [PSCustomObject] with Language and Code properties instead of a plain string
    [Parameter(
    )]
    [switch]$AsObject
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $code = $FencedCodeBlock.Lines.ToString()

    if ($AsObject) {
      [PSCustomObject]@{
        PSTypeName = 'PSMarkdig.FencedCodeBlock'
        Language   = $FencedCodeBlock.Info
        Code       = $code
      }
    } else {
      $code
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

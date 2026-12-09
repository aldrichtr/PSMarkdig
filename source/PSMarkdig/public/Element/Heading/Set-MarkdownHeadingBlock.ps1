
using namespace Markdig.Helpers
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines

function Set-MarkdownHeadingBlock {
  <#
  .SYNOPSIS
    Overwrite an existing heading's level and text.
  .DESCRIPTION
    Replaces both the level and the text of an existing HeadingBlock in the AST
    wholesale. Unlike Update-MarkdownHeadingBlock (which changes only the
    parameters given and leaves the rest untouched), both -Level and -Text are
    required here, matching Set-* overwrite semantics (see AGENTS.md).

  .EXAMPLE
    $doc | Select-MarkdownHeadingBlock -Level 2 | Select-Object -First 1 | Set-MarkdownHeadingBlock -Level 3 -Text 'New Title' -Document $doc
    # Replace the first H2's level and text
  #>
  [CmdletBinding(SupportsShouldProcess)]
  param(
    # The HeadingBlock to overwrite
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [HeadingBlock]$Heading,

    # The MarkdigDocument that contains this heading
    [Parameter(Mandatory)]
    [MarkdigDocument]$Document,

    # The heading level (1-6)
    [Parameter(Mandatory)]
    [ValidateRange(1, 6)]
    [int]$Level,

    # The heading text
    [Parameter(Mandatory)]
    [string]$Text,

    # Pass through the HeadingBlock on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $description = "Heading at line $($Heading.Line)"

    if ($PSCmdlet.ShouldProcess($description, 'Set heading')) {
      Write-Debug "Setting heading level to $Level and text to '$Text'"
      $Heading.Level = $Level
      $Heading.HeaderCharCount = $Level

      $literal = [LiteralInline]::new($Text)
      $container = [ContainerInline]::new()
      [void]$container.AppendChild($literal)
      $Heading.Inline = $container
    }

    if ($PassThru) {
      $Heading
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

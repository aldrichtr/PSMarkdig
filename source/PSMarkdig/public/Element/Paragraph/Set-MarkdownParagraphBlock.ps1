
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines

function Set-MarkdownParagraphBlock {
  <#
  .SYNOPSIS
    Overwrite an existing paragraph's text.
  .DESCRIPTION
    Replaces the text of an existing ParagraphBlock in the AST wholesale,
    matching Set-* overwrite semantics (see AGENTS.md). Unlike
    Update-MarkdownParagraphBlock, this function exists to make that
    overwrite intent explicit in a caller's own code, and is the overwrite
    counterpart that mirrors Set-MarkdownHeadingBlock/Set-MarkdownListItemBlock.

  .EXAMPLE
    $doc | Select-MarkdownParagraphBlock | Select-Object -First 1 | Set-MarkdownParagraphBlock -Text 'Replaced text.' -Document $doc
    # Replace the first paragraph's text
  #>
  [CmdletBinding(SupportsShouldProcess)]
  param(
    # The ParagraphBlock to overwrite
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [ParagraphBlock]$Paragraph,

    # The MarkdigDocument that contains this paragraph
    [Parameter(Mandatory)]
    [MarkdigDocument]$Document,

    # The paragraph text
    [Parameter(Mandatory)]
    [string]$Text,

    # Pass through the ParagraphBlock on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $description = "Paragraph at line $($Paragraph.Line)"

    if ($PSCmdlet.ShouldProcess($description, 'Set paragraph')) {
      Write-Debug "Setting paragraph text to '$Text'"
      $literal = [LiteralInline]::new($Text)
      $container = [ContainerInline]::new()
      [void]$container.AppendChild($literal)
      $Paragraph.Inline = $container
    }

    if ($PassThru) {
      $Paragraph
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

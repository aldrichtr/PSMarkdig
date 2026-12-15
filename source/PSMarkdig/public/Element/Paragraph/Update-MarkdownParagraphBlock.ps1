
using namespace Markdig.Helpers
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines

function Update-MarkdownParagraphBlock {
  <#
  .SYNOPSIS
    Modify an existing paragraph's text.
  .DESCRIPTION
    Changes the text of an existing ParagraphBlock in the AST. Accepts a
    ParagraphBlock from the pipeline (e.g., from Select-MarkdownParagraphBlock)
    and a reference to the parent MarkdigDocument.

  .EXAMPLE
    $doc | Select-MarkdownParagraphBlock | Select-Object -First 1 | Update-MarkdownParagraphBlock -Text 'New text.' -Document $doc
    # Change the text of the first paragraph
  #>
  [Alias('Update-MarkdownParagraph')]
  [CmdletBinding(SupportsShouldProcess)]
  param(
    # The ParagraphBlock to modify
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [ParagraphBlock]$Paragraph,

    # The MarkdigDocument that contains this paragraph
    [Parameter(Mandatory)]
    [MarkdigDocument]$Document,

    # New paragraph text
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

    if ($PSCmdlet.ShouldProcess($description, 'Modify paragraph')) {
      Write-Debug "Changing paragraph text to '$Text'"
      # Replace the inline content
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

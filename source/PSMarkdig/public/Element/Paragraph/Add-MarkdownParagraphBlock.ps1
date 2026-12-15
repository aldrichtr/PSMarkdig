
using namespace Markdig.Helpers
using namespace Markdig.Parsers
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines

function Add-MarkdownParagraphBlock {
  <#
  .SYNOPSIS
    Add a new paragraph to a parsed markdown document.
  .DESCRIPTION
    Creates a new ParagraphBlock with the specified text and inserts it into
    the document AST at the given position.

    Trivia (trailing newline, blank line separation) is set explicitly so the
    RoundtripRenderer produces well-formed output.

  .EXAMPLE
    $doc | Add-MarkdownParagraphBlock -Text 'A new paragraph.'
    # Appends a paragraph at the end of the document

  .EXAMPLE
    $doc | Add-MarkdownParagraphBlock -Text 'Intro text.' -Position 0
    # Inserts a paragraph at the very beginning
  #>
  [Alias('Add-MarkdownParagraph')]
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

    # The paragraph text
    [Parameter(Mandatory)]
    [string]$Text,

    # Position (0-based block index) to insert the paragraph.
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
    # Create the ParagraphBlock
    # ParagraphBlock requires a BlockParser - use the built-in ParagraphBlockParser
    $paragraph = [ParagraphBlock]::new([ParagraphBlockParser]::new())
    $paragraph.Column = 0

    # Set trivia for proper roundtrip rendering:
    # - NewLine = the line ending at the end of this block
    # - LinesBefore = blank lines surrounding the paragraph
    $paragraph.NewLine = (Get-MarkdownLineEnding $Document)

    # Add a blank line before the paragraph (unless it's at position 0)
    if ($Position -ne 0 -and $Document.Ast.Count -gt 0) {
      $paragraph.LinesBefore = [System.Collections.Generic.List[StringSlice]]::new()
      $paragraph.LinesBefore.Add([StringSlice]::new('', $paragraph.NewLine))
    }

    # Create the inline content (the paragraph text)
    $literal = [LiteralInline]::new($Text)
    $container = [ContainerInline]::new()
    [void]$container.AppendChild($literal)
    $paragraph.Inline = $container

    # Insert into the document at the specified position
    $description = "Paragraph '$Text' at position $(if ($Position -lt 0) { 'end' } else { $Position })"
    if ($PSCmdlet.ShouldProcess($description, 'Add paragraph')) {
      if ($Position -lt 0 -or $Position -ge $Document.Ast.Count) {
        $Document.Ast.Add($paragraph)
      } else {
        $Document.Ast.Insert($Position, $paragraph)
      }

      Write-Debug "Added paragraph '$Text' at position $(if ($Position -lt 0) { 'end' } else { $Position })"

      if ($PassThru) {
        $Document
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

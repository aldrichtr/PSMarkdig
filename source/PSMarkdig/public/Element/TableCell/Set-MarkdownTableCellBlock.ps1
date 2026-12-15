
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines

function Set-MarkdownTableCellBlock {
  <#
  .SYNOPSIS
    Overwrite an existing table cell's text, and optionally its span.
  .DESCRIPTION
    Replaces an existing TableCell's content wholesale with -Text, and optionally
    its ColumnSpan/RowSpan. Unlike Update-MarkdownTableCellBlock (identical for text,
    since a cell has only one piece of content to replace), this also exposes
    -ColumnSpan/-RowSpan since Set-* is the overwrite verb for every property a
    caller might want to replace at once (see AGENTS.md); Update- intentionally
    leaves them out to keep it a pure "change the text" operation.

    GFM pipe-table markdown has no source syntax for a merged/spanning cell at all
    (unlike HTML tables' colspan/rowspan attributes) - ColumnSpan/RowSpan are
    AST-only properties here; setting them changes what Select-/ConvertFrom- read
    back, but Write-MarkdownElement's pipe-table renderer still writes one "| text
    |" per cell and cannot express the span in the rendered text.
  .EXAMPLE
    $cell | Set-MarkdownTableCellBlock -Text 'Spans two columns' -ColumnSpan 2
  #>
  [CmdletBinding(SupportsShouldProcess)]
  [OutputType([MarkdigElement])]
  param(
    # The TableCell to overwrite, wrapped in a MarkdigElement (see ADR-0015)
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$Cell,

    # New text for the cell
    [Parameter(Mandatory)]
    [string]$Text,

    # New column span for the cell
    [Parameter()]
    [int]$ColumnSpan,

    # New row span for the cell
    [Parameter()]
    [int]$RowSpan,

    # Pass through the TableCell on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $cellBlock = $Cell.Element
    $description = "cell at line $($cellBlock.Line)"

    if ($PSCmdlet.ShouldProcess($description, 'Set table cell')) {
      Write-Debug "Setting table cell text to '$Text'"

      $cellBlock.Clear()
      $para = [ParagraphBlock]::new()
      $inline = [ContainerInline]::new()
      [void]$inline.AppendChild([LiteralInline]::new($Text))
      $para.Inline = $inline
      [void]$cellBlock.Add($para)

      if ($PSBoundParameters.ContainsKey('ColumnSpan')) {
        $cellBlock.ColumnSpan = $ColumnSpan
      }
      if ($PSBoundParameters.ContainsKey('RowSpan')) {
        $cellBlock.RowSpan = $RowSpan
      }
    }

    if ($PassThru) {
      [MarkdigElement]::new($cellBlock, $Cell.Document)
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

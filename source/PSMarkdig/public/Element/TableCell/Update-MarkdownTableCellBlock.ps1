
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines

function Update-MarkdownTableCellBlock {
  <#
  .SYNOPSIS
    Modify an existing table cell's text in place.
  .DESCRIPTION
    Changes the text of an existing TableCell in the AST, leaving every other cell
    and the cell's ColumnIndex/ColumnSpan/RowSpan untouched. Accepts a TableCell from
    the pipeline (e.g., from Select-MarkdownTableCellBlock).

    Replacing -Text replaces the cell's existing ParagraphBlock content wholesale
    with a single LiteralInline - any formatting (links, emphasis, etc.) the cell
    previously held is lost.
  .EXAMPLE
    $doc | Select-MarkdownTableCellBlock -ColumnIndex 0 | Update-MarkdownTableCellBlock -Text 'Updated'
    # Change the text of every cell in the first column
  #>
  [CmdletBinding(SupportsShouldProcess)]
  [OutputType([MarkdigElement])]
  param(
    # The TableCell to modify, wrapped in a MarkdigElement (see ADR-0015)
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$Cell,

    # New text for the cell
    [Parameter(Mandatory)]
    [string]$Text,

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

    if ($PSCmdlet.ShouldProcess($description, 'Modify table cell')) {
      Write-Debug "Changing table cell text to '$Text'"

      $cellBlock.Clear()
      $para = [ParagraphBlock]::new()
      $inline = [ContainerInline]::new()
      [void]$inline.AppendChild([LiteralInline]::new($Text))
      $para.Inline = $inline
      [void]$cellBlock.Add($para)
    }

    if ($PassThru) {
      [MarkdigElement]::new($cellBlock, $Cell.Document)
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

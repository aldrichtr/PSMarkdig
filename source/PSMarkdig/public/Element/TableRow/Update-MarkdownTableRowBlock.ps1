
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines
using namespace Markdig.Extensions.Tables

function Update-MarkdownTableRowBlock {
  <#
  .SYNOPSIS
    Modify one or more cells' text (and/or header state) of an existing table row.
  .DESCRIPTION
    Changes the text of one or more cells in an existing TableRow in place, leaving
    every other cell untouched, and/or toggles the row's IsHeader flag. Accepts a
    TableRow from the pipeline (e.g., from Select-MarkdownTableRowBlock).

    Each targeted cell's existing ParagraphBlock content is replaced wholesale with a
    single LiteralInline built from the given text - any formatting (links, emphasis,
    etc.) the cell previously held is lost; this is a text-replacement operation, not
    a structural edit. Use Set-MarkdownTableRowBlock to replace the whole row (every
    cell) at once.
  .EXAMPLE
    $row | Update-MarkdownTableRowBlock -Cells @{0 = 'New A'; 2 = 'New C'}
    # Change only columns 0 and 2, leaving column 1 untouched

  .EXAMPLE
    $row | Update-MarkdownTableRowBlock -Header
    # Mark an existing row as a header row
  #>
  [CmdletBinding(SupportsShouldProcess)]
  [OutputType([MarkdigElement])]
  param(
    # The TableRow to modify, wrapped in a MarkdigElement (see ADR-0015)
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$Row,

    # A map of 0-based column index -> new cell text. Only the given indexes change.
    [Parameter()]
    [hashtable]$Cells,

    # Mark the row as a header row
    [Parameter()]
    [switch]$Header,

    # Mark the row as a data (non-header) row
    [Parameter()]
    [switch]$DataRow,

    # Pass through the TableRow on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $rowBlock = $Row.Element
    $description = "row of $($rowBlock.Count) cell(s) at line $($rowBlock.Line)"

    if ($PSCmdlet.ShouldProcess($description, 'Modify table row')) {
      if ($PSBoundParameters.ContainsKey('Cells')) {
        foreach ($index in $Cells.Keys) {
          if ($index -ge $rowBlock.Count) {
            Write-Debug "Column index $index is out of range for a row with $($rowBlock.Count) cell(s); skipping"
            continue
          }
          $cell = $rowBlock[$index]
          $cell.Clear()
          $para = [ParagraphBlock]::new()
          $inline = [ContainerInline]::new()
          [void]$inline.AppendChild([LiteralInline]::new([string]$Cells[$index]))
          $para.Inline = $inline
          [void]$cell.Add($para)
          Write-Debug "Set column $index text to '$($Cells[$index])'"
        }
      }

      if ($Header) {
        $rowBlock.IsHeader = $true
      } elseif ($DataRow) {
        $rowBlock.IsHeader = $false
      }
    }

    if ($PassThru) {
      [MarkdigElement]::new($rowBlock, $Row.Document)
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}


using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines
using namespace Markdig.Extensions.Tables

function Add-MarkdownTableRowBlock {
  <#
  .SYNOPSIS
    Add a new row to an existing table.
  .DESCRIPTION
    Builds a new Markdig.Extensions.Tables.TableRow/TableCell directly (unlike the
    ListBlock family, direct construction of Table/TableRow/TableCell renders
    correctly through the custom Roundtrip renderer - see the ADR for the table
    family) and inserts it into the given Table at the given position.

    Each cell is a single ParagraphBlock containing one LiteralInline with the given
    text; literal pipe characters are not supported in -Cells text (escape them
    yourself with '\|' if needed - the renderer does not re-escape on write).
  .EXAMPLE
    $table | Add-MarkdownTableRowBlock -Cells 'Alice', '30'
    # Appends a data row at the end of the table

  .EXAMPLE
    $table | Add-MarkdownTableRowBlock -Cells 'Name', 'Age' -Header -Position 0
    # Inserts a new header row at the very beginning (replacing the header is
    # Set-MarkdownTableRowBlock's job; this just inserts another row)
  #>
  [Alias('Add-MarkdownTableRow')]
  [CmdletBinding(
    SupportsShouldProcess
  )]
  [OutputType([MarkdigElement])]
  param(
    # The Table to add the row to, wrapped in a MarkdigElement (see ADR-0015)
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$Table,

    # The new row's cell text, in column order
    [Parameter(Mandatory)]
    [string[]]$Cells,

    # Mark the new row as a header row
    [Parameter()]
    [switch]$Header,

    # Position (0-based row index) to insert the new row.
    # -1 or omitting appends at the end.
    [Parameter()]
    [int]$Position = -1,

    # Pass through the new TableRow on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $tableBlock = $Table.Element

    $resolvedPosition = $Position
    if ($resolvedPosition -lt 0 -or $resolvedPosition -gt $tableBlock.Count) {
      $resolvedPosition = $tableBlock.Count
    }
    $isAppend = ($resolvedPosition -eq $tableBlock.Count)

    $newRow = [TableRow]::new()
    $newRow.IsHeader = [bool]$Header
    foreach ($text in $Cells) {
      $cell = [TableCell]::new()
      $para = [ParagraphBlock]::new()
      $inline = [ContainerInline]::new()
      [void]$inline.AppendChild([LiteralInline]::new($text))
      $para.Inline = $inline
      [void]$cell.Add($para)
      [void]$newRow.Add($cell)
    }

    $description = "row of $($Cells.Count) cell(s) at position $(if ($isAppend) { 'end' } else { $resolvedPosition })"
    if ($PSCmdlet.ShouldProcess($description, 'Add table row')) {
      if ($isAppend) {
        [void]$tableBlock.Add($newRow)
      } else {
        [void]$tableBlock.Insert($resolvedPosition, $newRow)
      }

      # Grow ColumnDefinitions to cover a row wider than any seen so far - see the
      # equivalent guard in Update-MarkdownTableBlock.
      while ($tableBlock.ColumnDefinitions.Count -lt $Cells.Count) {
        $tableBlock.ColumnDefinitions.Add([TableColumnDefinition]::new())
      }

      Write-Debug "Added table row at position $(if ($isAppend) { 'end' } else { $resolvedPosition })"

      if ($PassThru) {
        [MarkdigElement]::new($newRow, $Table.Document)
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

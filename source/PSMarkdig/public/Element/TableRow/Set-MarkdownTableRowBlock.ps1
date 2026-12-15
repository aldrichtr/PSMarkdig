
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines
using namespace Markdig.Extensions.Tables

function Set-MarkdownTableRowBlock {
  <#
  .SYNOPSIS
    Overwrite an existing table row's cells wholesale.
  .DESCRIPTION
    Replaces every cell of an existing TableRow in place with new cells built from
    -Cells, in column order; unlike Update-MarkdownTableRowBlock (which changes only
    the cells given by index and leaves the rest untouched), -Cells here replaces the
    entire row, matching Set-* overwrite semantics (see AGENTS.md).

    Each new cell is a single ParagraphBlock containing one LiteralInline with the
    given text; any formatting the row's previous cells held (links, emphasis, etc.)
    is lost. Unlike Set-MarkdownTableBlock (which reparses generated source), this
    constructs the new cells directly and swaps them into the existing row - the
    table's own ColumnDefinitions/alignment is untouched.
  .EXAMPLE
    $row | Set-MarkdownTableRowBlock -Cells 'New A', 'New B'
    # Replace every cell in the row
  #>
  [CmdletBinding(SupportsShouldProcess)]
  [OutputType([MarkdigElement])]
  param(
    # The TableRow to overwrite, wrapped in a MarkdigElement (see ADR-0015)
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$Row,

    # The row's new cell text, in column order. Replaces every existing cell.
    [Parameter(Mandatory)]
    [string[]]$Cells,

    # Mark the row as a header row
    [Parameter()]
    [switch]$Header,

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

    if ($PSCmdlet.ShouldProcess($description, 'Set table row')) {
      $rowBlock.Clear()
      foreach ($text in $Cells) {
        $cell = [TableCell]::new()
        $para = [ParagraphBlock]::new()
        $inline = [ContainerInline]::new()
        [void]$inline.AppendChild([LiteralInline]::new($text))
        $para.Inline = $inline
        [void]$cell.Add($para)
        [void]$rowBlock.Add($cell)
      }

      if ($PSBoundParameters.ContainsKey('Header')) {
        $rowBlock.IsHeader = [bool]$Header
      }

      # Grow the owning Table's ColumnDefinitions to cover a row wider than any seen
      # so far - see the equivalent guard in Add-MarkdownTableRowBlock.
      $tableBlock = $rowBlock.Parent
      if ($null -ne $tableBlock) {
        while ($tableBlock.ColumnDefinitions.Count -lt $Cells.Count) {
          $tableBlock.ColumnDefinitions.Add([TableColumnDefinition]::new())
        }
      }

      Write-Debug "Set table row cells to: $($Cells -join ', ')"
    }

    if ($PassThru) {
      [MarkdigElement]::new($rowBlock, $Row.Document)
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

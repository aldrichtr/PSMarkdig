
using namespace Markdig.Syntax
using namespace Markdig.Extensions.Tables

function Select-MarkdownTableCellBlock {
  <#
  .SYNOPSIS
    Get table cell blocks from a parsed markdown document.
  .DESCRIPTION
    Returns Markdig.Extensions.Tables.TableCell elements from the AST, each wrapped in a
    [MarkdigElement] (see ADR-0015). Accepts a [MarkdigDocument] wrapper, a raw
    [MarkdownObject], or a [MarkdigElement] (e.g. a Table or TableRow from
    Select-MarkdownTableBlock/Select-MarkdownTableRowBlock, to scope the search).

    Markdig's pipe-table parser leaves every TableCell.ColumnIndex at its constructor
    default of -1 (confirmed against Markdig 1.6.0 source/AST dumps) - it is never
    populated during parsing. This function computes it from the cell's position in its
    row (Parent.IndexOf(cell)) and stamps it onto the cell before returning, so every
    other function in this Group (and callers) can rely on ColumnIndex being correct.
  .EXAMPLE
    $doc | Select-MarkdownTableCellBlock
    # Returns every table cell in the document

  .EXAMPLE
    $doc | Select-MarkdownTableBlock | Select-MarkdownTableRowBlock -Header | Select-MarkdownTableCellBlock
    # Returns only the header cells of the first table
  #>
  [Alias('Select-MarkdownTableCell')]
  [CmdletBinding()]
  [OutputType([MarkdigElement])]
  param(
    # The MarkdigDocument wrapper, a MarkdigElement (e.g. a Table/TableRow), or raw
    # MarkdownObject (document, a specific Table, or a specific TableRow) to search
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [object]$Element,

    # Only return cells at the given 0-based column index
    [Parameter()]
    [int]$ColumnIndex = -1
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    # Unwrap if we received a MarkdigDocument or MarkdigElement wrapper
    if ($Element -is [MarkdigDocument]) {
      $document = $Element
      $mdObject = $Element.Ast
    } elseif ($Element -is [MarkdigElement]) {
      $document = $Element.Document
      $mdObject = $Element.Element
    } elseif ($Element -is [MarkdownObject]) {
      $document = $null
      $mdObject = $Element
    } else {
      throw "Element must be a [MarkdigDocument], [MarkdigElement], or [Markdig.Syntax.MarkdownObject]. Got: $($Element.GetType().FullName)"
    }

    # The pipeline (e.g. after Select-Object) may have wrapped a raw Markdig
    # object in a PSObject; unwrap it so reflection-based calls downstream work.
    if ($mdObject -is [System.Management.Automation.PSObject]) {
      $mdObject = $mdObject.PSObject.BaseObject
    }

    $cells = Select-MarkdigDescendant -Element $mdObject -Type 'Markdig.Extensions.Tables.TableCell'

    # TableCell is a ContainerBlock (IList<Block>/IEnumerable); Select-MarkdigDescendant
    # returns a scalar TableCell directly (not wrapped in a collection) when exactly one
    # match exists. Running `foreach` over that scalar would enumerate INTO the cell's own
    # children (its ParagraphBlock) rather than treat the cell itself as the one match -
    # see the analogous ListItemBlock case in Select-MarkdownListItemBlock.
    if ($cells -is [TableCell]) {
      $cells = , $cells
    }

    foreach ($cell in $cells) {
      # Stamp the real column index - see .DESCRIPTION.
      $row = $cell.Parent
      if ($null -ne $row) {
        $cell.ColumnIndex = $row.IndexOf($cell)
      }

      if ($ColumnIndex -ge 0 -and $cell.ColumnIndex -ne $ColumnIndex) { continue }

      [MarkdigElement]::new($cell, $document)
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

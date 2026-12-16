
using namespace Markdig.Syntax
using namespace Markdig.Extensions.Tables

function Select-MarkdownTableRowBlock {
  <#
  .SYNOPSIS
    Get table row blocks from a parsed markdown document.
  .DESCRIPTION
    Returns Markdig.Extensions.Tables.TableRow elements from the AST, each wrapped in a
    [MarkdigElement] (see ADR-0015). Accepts a [MarkdigDocument] wrapper, a raw
    [MarkdownObject], or a [MarkdigElement] (e.g. a Table from Select-MarkdownTableBlock,
    to scope the search to a single table). Optionally filter to only the header row or
    only data (non-header) rows.
  .EXAMPLE
    $doc | Select-MarkdownTableRowBlock
    # Returns every table row in the document

  .EXAMPLE
    $doc | Select-MarkdownTableBlock | Select-MarkdownTableRowBlock
    # Returns only the rows belonging to the first table

  .EXAMPLE
    $doc | Select-MarkdownTableRowBlock -Header
    # Returns only header rows
  #>
  [Alias('Select-MarkdownTableRow')]
  [CmdletBinding()]
  [OutputType([MarkdigElement])]
  param(
    # The MarkdigDocument wrapper, a MarkdigElement (e.g. a Table), or raw
    # MarkdownObject (document, or a specific Table) to search
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [object]$Element,

    # Only return the header row
    [Parameter()]
    [switch]$Header,

    # Only return data (non-header) rows
    [Parameter()]
    [switch]$DataRow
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

    $rows = Select-MarkdigDescendant -Element $mdObject -Type 'Markdig.Extensions.Tables.TableRow'

    # TableRow is a ContainerBlock (IList<Block>/IEnumerable); Select-MarkdigDescendant
    # returns a scalar TableRow directly (not wrapped in a collection) when exactly one
    # match exists. Running `foreach` over that scalar would enumerate INTO the row's own
    # children (its TableCells) rather than treat the row itself as the one match - see
    # the analogous ListItemBlock case in Select-MarkdownListItemBlock.
    if ($rows -is [TableRow]) {
      $rows = , $rows
    }

    foreach ($row in $rows) {
      if ($Header -and -not $row.IsHeader) { continue }
      if ($DataRow -and $row.IsHeader) { continue }

      [MarkdigElement]::new($row, $document)
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

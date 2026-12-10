
using namespace Markdig.Syntax

function Select-MarkdownListItemBlock {
  <#
  .SYNOPSIS
    Get list item blocks from a parsed markdown document.
  .DESCRIPTION
    Returns ListItemBlock elements from the AST, each wrapped in a [MarkdigElement]
    (see ADR-0015). Accepts a [MarkdigDocument] wrapper, a raw [MarkdownObject], or a
    [MarkdigElement] (e.g. a ListBlock from Select-MarkdownListBlock, to scope the
    search to a single list). Optionally filter to only task-list items (those with a
    checkbox) and by their Checked state.
  .EXAMPLE
    $doc | Select-MarkdownListItemBlock
    # Returns every list item in the document

  .EXAMPLE
    $doc | Select-MarkdownListBlock | Select-MarkdownListItemBlock
    # Returns only the items belonging to the first list

  .EXAMPLE
    $doc | Select-MarkdownListItemBlock -TaskList -Checked
    # Returns only the checked task-list items
  #>
  [Alias('Select-MarkdownListItem')]
  [CmdletBinding()]
  [OutputType([MarkdigElement])]
  param(
    # The MarkdigDocument wrapper, a MarkdigElement (e.g. a ListBlock), or raw
    # MarkdownObject (document, or a specific ListBlock) to search
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [object]$Element,

    # Only return items that are task-list items (have a checkbox)
    [Parameter()]
    [switch]$TaskList,

    # Only return task-list items that are checked (implies -TaskList)
    [Parameter()]
    [switch]$Checked,

    # Only return task-list items that are unchecked (implies -TaskList)
    [Parameter()]
    [switch]$Unchecked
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

    $items = Select-MarkdigDescendant -Element $mdObject -Type 'Markdig.Syntax.ListItemBlock'

    # ListItemBlock is a ContainerBlock (IList<Block>/IEnumerable); Select-MarkdigDescendant
    # returns a scalar ListItemBlock directly (not wrapped in a collection) when exactly one
    # match exists. Running `foreach` over that scalar would enumerate INTO the item's own
    # children (its ParagraphBlock) rather than treat the item itself as the one match - this
    # is ordinary PowerShell foreach behavior for any IEnumerable, not specific to the
    # pipeline/Where-Object hazard documented below. Check for the scalar case explicitly
    # before looping.
    if ($items -is [ListItemBlock]) {
      $items = , $items
    }

    foreach ($item in $items) {
      $task = $null
      if ($Checked -or $Unchecked -or $TaskList) {
        $task = Get-MarkdigListItemTask -ListItem $item
        if ($null -eq $task) { continue }
      }

      if ($Checked) {
        if ($null -eq $task) { $task = Get-MarkdigListItemTask -ListItem $item }
        if (-not $task.Checked) { continue }
      } elseif ($Unchecked) {
        if ($null -eq $task) { $task = Get-MarkdigListItemTask -ListItem $item }
        if ($task.Checked) { continue }
      }

      [MarkdigElement]::new($item, $document)
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}


using namespace Markdig.Syntax

function Select-MarkdownListItemBlock {
  <#
  .SYNOPSIS
    Get list item blocks from a parsed markdown document.
  .DESCRIPTION
    Returns ListItemBlock elements from the AST. Accepts a [MarkdigDocument]
    wrapper or raw [MarkdownObject] (such as a specific ListBlock to scope the
    search to a single list). Optionally filter to only task-list items
    (those with a checkbox) and by their Checked state.
  .EXAMPLE
    $doc | Select-MarkdownListItemBlock
    # Returns every list item in the document

  .EXAMPLE
    $doc | Select-MarkdownListBlock | Select-Object -First 1 | Select-MarkdownListItemBlock
    # Returns only the items belonging to the first list

  .EXAMPLE
    $doc | Select-MarkdownListItemBlock -TaskList -Checked
    # Returns only the checked task-list items
  #>
  [Alias('Select-MarkdownListItem')]
  [CmdletBinding()]
  param(
    # The MarkdigDocument wrapper or raw MarkdownObject (document, or a specific ListBlock)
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
    # Unwrap if we received a MarkdigDocument wrapper
    if ($Element -is [MarkdigDocument]) {
      $mdObject = $Element.Ast
    } elseif ($Element -is [MarkdownObject]) {
      $mdObject = $Element
    } else {
      throw "Element must be a [MarkdigDocument] or [Markdig.Syntax.MarkdownObject]. Got: $($Element.GetType().FullName)"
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

    # Passing a scalar match through ANY pipeline stage (Where-Object, |, etc.) lets
    # PowerShell unroll it into its own children instead of treating it as a single item.
    # A plain foreach loop (not a pipeline) does not have this hazard, so filtering is done
    # here with foreach/if rather than Where-Object, and every surviving item is re-emitted
    # with the unary comma operator so it stays intact for both piped and direct-assignment
    # callers - even a single match.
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

      , $item
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

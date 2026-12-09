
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

    if ($Checked -or $Unchecked -or $TaskList) {
      $items = $items | Where-Object { $null -ne (Get-MarkdigListItemTask -ListItem $_) }
    }

    if ($Checked) {
      $items = $items | Where-Object { (Get-MarkdigListItemTask -ListItem $_).Checked }
    } elseif ($Unchecked) {
      $items = $items | Where-Object { -not (Get-MarkdigListItemTask -ListItem $_).Checked }
    }

    # ListItemBlock is a ContainerBlock (IList<Block>/IEnumerable); emitting it bare lets
    # PowerShell's pipeline unroll a single item into its own children instead of returning
    # the item itself. Wrap each result with the unary comma operator so every item - even a
    # single match - passes through intact for both piped and direct-assignment callers.
    foreach ($item in $items) {
      , $item
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

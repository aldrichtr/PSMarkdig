
function Select-MarkdownTaskList {
  <#
  .SYNOPSIS
    Get task-list items from a parsed markdown document.
  .DESCRIPTION
    A thin convenience wrapper over Select-MarkdownListItemBlock -TaskList (see
    ADR-0016). A markdown task-list item ("- [ ] foo" / "- [x] foo") is not a distinct
    Markdig AST node type - it's a plain Markdig.Syntax.ListItemBlock whose paragraph
    inline content happens to contain a Markdig.Extensions.TaskLists.TaskList checkbox.
    This function hides that detail so callers never pass -TaskList themselves. Returns
    the same [MarkdigElement]-wrapped ListItemBlocks as Select-MarkdownListItemBlock,
    always filtered to only task-list items.

  .EXAMPLE
    $doc | Select-MarkdownTaskList
    # Returns every task-list item in the document

  .EXAMPLE
    $doc | Select-MarkdownListBlock | Select-MarkdownTaskList
    # Returns only the task-list items belonging to the first list

  .EXAMPLE
    $doc | Select-MarkdownTaskList -Checked
    # Returns only the checked task-list items
  #>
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

    # Only return task-list items that are checked
    [Parameter()]
    [switch]$Checked,

    # Only return task-list items that are unchecked
    [Parameter()]
    [switch]$Unchecked
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    Select-MarkdownListItemBlock -Element $Element -TaskList -Checked:$Checked -Unchecked:$Unchecked
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

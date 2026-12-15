
function Add-MarkdownTaskList {
  <#
  .SYNOPSIS
    Add a new task-list item to an existing list.
  .DESCRIPTION
    A thin convenience wrapper over Add-MarkdownListItemBlock -TaskList (see ADR-0016).
    A markdown task-list item ("- [ ] foo" / "- [x] foo") is not a distinct Markdig AST
    node type - it's a plain Markdig.Syntax.ListItemBlock whose paragraph inline content
    happens to contain a Markdig.Extensions.TaskLists.TaskList checkbox. This function
    always creates that checkbox, so callers never pass -TaskList themselves - just
    -Checked to control its initial state.

  .EXAMPLE
    $list | Add-MarkdownTaskList -Text 'Buy milk'
    # Appends an unchecked task-list item at the end of the list

  .EXAMPLE
    $list | Add-MarkdownTaskList -Text 'Buy milk' -Checked
    # Appends a checked task-list item
  #>
  [CmdletBinding(
    SupportsShouldProcess
  )]
  [OutputType([MarkdigElement])]
  param(
    # The ListBlock to add the item to, wrapped in a MarkdigElement (see ADR-0015)
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$List,

    # The task-list item's text
    [Parameter(Mandatory)]
    [string]$Text,

    # Mark the new task-list item as checked
    [Parameter()]
    [switch]$Checked,

    # Position (0-based item index) to insert the new item.
    # -1 or omitting appends at the end.
    [Parameter()]
    [int]$Position = -1,

    # Pass through the new ListItemBlock on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    Add-MarkdownListItemBlock -List $List -Text $Text -Position $Position -TaskList -Checked:$Checked -PassThru:$PassThru
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

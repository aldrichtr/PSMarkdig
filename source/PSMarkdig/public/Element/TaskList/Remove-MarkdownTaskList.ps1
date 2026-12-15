
using namespace Markdig.Syntax

function Remove-MarkdownTaskList {
  <#
  .SYNOPSIS
    Remove a task-list item from the document AST.
  .DESCRIPTION
    A thin convenience wrapper over Remove-MarkdownListItemBlock (see ADR-0016). A
    markdown task-list item is a plain Markdig.Syntax.ListItemBlock with a checkbox
    inline, so removal is identical to removing any other list item - this function
    exists purely to let callers speak in task-list vocabulary (-TaskItem) instead of
    -ListItem.

    If the given item has no checkbox (it isn't actually a task-list item),
    a warning is written and the item is still removed - consistent with this
    project's existing "wrong kind of item" handling (see
    Update-MarkdownListItemBlock's -Checked/-Unchecked no-op on a plain item), but
    escalated to Write-Warning rather than Write-Debug here because removal, unlike a
    no-op flag, is destructive and the caller likely has the wrong item in hand.

  .EXAMPLE
    $doc | Select-MarkdownTaskList -Checked | Remove-MarkdownTaskList -Document $doc
    # Remove all checked task-list items from the document
  #>
  [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
  param(
    # The task-list item to remove, wrapped in a MarkdigElement (see ADR-0015)
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$TaskItem,

    # The MarkdigDocument that contains this task-list item (needed to mark dirty)
    [Parameter(Mandatory)]
    [MarkdigDocument]$Document
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $rawItem = $TaskItem.Element
    if ($rawItem -is [ListItemBlock]) {
      $task = Get-MarkdigListItemTask -ListItem $rawItem
      if ($null -eq $task) {
        Write-Warning 'The given item has no task-list checkbox; removing it anyway.'
      }
    }

    $description = "Task-list item at line $($rawItem.Line)"
    if ($PSCmdlet.ShouldProcess($description, 'Remove task-list item')) {
      # This wrapper owns ShouldProcess/-WhatIf for the caller; bypass
      # Remove-MarkdownListItemBlock's own prompt with -Confirm:$false so the
      # mutation isn't gated twice.
      Remove-MarkdownListItemBlock -ListItem $TaskItem -Document $Document -Confirm:$false
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

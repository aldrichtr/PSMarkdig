
using namespace Markdig.Syntax

function Get-MarkdigListItemTask {
  <#
  .SYNOPSIS
    Return the TaskList inline (checkbox) for a list item, if it is a task-list item.
  .DESCRIPTION
    Walks the descendants of the given ListItemBlock looking for a
    Markdig.Extensions.TaskLists.TaskList inline. Returns $null when the item
    is a plain (non-task) list item.
  #>
  [CmdletBinding()]
  param(
    [Parameter(
      Mandatory,
      Position = 0
    )]
    [ListItemBlock]$ListItem
  )
  process {
    Select-MarkdigDescendant -Element $ListItem -Type 'Markdig.Extensions.TaskLists.TaskList' | Select-Object -First 1
  }
}

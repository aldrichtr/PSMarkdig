
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines
using namespace Markdig.Extensions.TaskLists

function ConvertFrom-MarkdownTaskList {
  <#
  .SYNOPSIS
    Convert a task-list item block into a structured object with its text and checked state.
  .DESCRIPTION
    Walks a task-list item's paragraph content the same way
    ConvertFrom-MarkdownListItemBlock does (recreating markdown link syntax unless
    -NoLink is given), but instead of returning a flat string with "[x]"/"[ ]" baked
    into the text, returns a [PSCustomObject] (PSTypeName 'PSMarkdig.TaskListItem')
    with a real [bool] -Checked property and a -Text property that has the checkbox
    marker stripped out - so callers get the checked state as $true/$false instead
    of having to parse it back out of the text (see ADR-0016).

    If the given item has no checkbox (it isn't actually a task-list item), -Checked
    is returned as $null (rather than $false) to distinguish "not a task item" from
    "an unchecked task item" - and a warning is written, consistent with
    Remove-MarkdownTaskList's handling of the same "wrong kind of item" case.

  .EXAMPLE
    $item | ConvertFrom-MarkdownTaskList
    # @{ Text = 'Buy milk'; Checked = $false }

  .EXAMPLE
    $item | ConvertFrom-MarkdownTaskList -NoLink
  #>
  [CmdletBinding()]
  [OutputType([PSCustomObject])]
  param(
    # The task-list item, wrapped in a MarkdigElement (see ADR-0015)
    [Parameter(
      ValueFromPipeline
    )]
    [MarkdigElement]$TaskItem,

    # Return the text only without link markup
    [Parameter()]
    [switch]$NoLink
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $itemText = ''
    $checked = $null

    $rawItem = $TaskItem.Element
    if ($rawItem -is [ListItemBlock]) {
      $task = Get-MarkdigListItemTask -ListItem $rawItem
      if ($null -ne $task) {
        $checked = [bool]$task.Checked
      } else {
        Write-Warning 'The given item has no task-list checkbox; returning Checked = $null.'
      }
    }

    $paragraph = $rawItem[0]
    if ($null -ne $paragraph -and $paragraph -is [ParagraphBlock] -and $null -ne $paragraph.Inline) {
      $child = $paragraph.Inline.FirstChild
      while ($null -ne $child) {
        if ($child -is [LinkInline]) {
          if ($NoLink) {
            $itemText += $child.FirstChild.Content.ToString()
          } else {
            $itemText += ( -join ('[', $child.FirstChild.Content.ToString(), ']'))
            $itemText += ( -join ('(', $child.Url, ')' ))
          }
        } elseif ($child -is [TaskList]) {
          # The checkbox is reported via -Checked, not baked into the text.
        } elseif ($child -is [LineBreakInline]) {
          # Trailing hard line break added for roundtrip rendering; not part of the text
        } else {
          $itemText += $child.Content.ToString()
        }
        $child = $child.NextSibling
      }
    }

    [PSCustomObject]@{
      PSTypeName = 'PSMarkdig.TaskListItem'
      Text       = $itemText.Trim()
      Checked    = $checked
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

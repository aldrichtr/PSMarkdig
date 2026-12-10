
using namespace Markdig.Helpers
using namespace Markdig.Parsers
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines
using namespace Markdig.Extensions.TaskLists

function Add-MarkdownListItemBlock {
  <#
  .SYNOPSIS
    Add a new item to an existing list.
  .DESCRIPTION
    Creates a new ListItemBlock with the given text and inserts it into the
    specified ListBlock at the given position. Works for both unordered and
    ordered lists (the new item's bullet/number is derived from the list and
    its neighbor). Optionally creates a task-list item with a checkbox.

    Trivia (leading space, trailing line break) is set explicitly so the
    RoundtripRenderer produces well-formed output. Inserting into the middle
    of an ordered list does not renumber the items that follow it - use
    Update-MarkdownListItemBlock if sequential numbering matters.

    Markdig has no Roundtrip renderer for Markdig.Extensions.TaskLists.TaskList,
    so a task item's "[ ]"/"[x]" marker is not written back out by
    Write-MarkdownElement (pre-existing Markdig limitation). The Checked state
    on the AST is still set correctly and can be read back by
    Select-MarkdownListItemBlock/ConvertFrom-MarkdownListItemBlock.

  .EXAMPLE
    $list | Add-MarkdownListItemBlock -Text 'New Item'
    # Appends an item at the end of the list

  .EXAMPLE
    $list | Add-MarkdownListItemBlock -Text 'First' -Position 0
    # Inserts an item at the very beginning of the list

  .EXAMPLE
    $list | Add-MarkdownListItemBlock -Text 'Buy milk' -TaskList -Checked
    # Appends a checked task-list item
  #>
  [Alias('Add-MarkdownListItem')]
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

    # The list item's text
    [Parameter(Mandatory)]
    [string]$Text,

    # Position (0-based item index) to insert the new item.
    # -1 or omitting appends at the end.
    [Parameter()]
    [int]$Position = -1,

    # Create a task-list item (adds a checkbox)
    [Parameter()]
    [switch]$TaskList,

    # Mark the task-list item as checked (implies -TaskList)
    [Parameter()]
    [switch]$Checked,

    # Pass through the new ListItemBlock on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $listBlock = $List.Element
    $isTask = $TaskList -or $Checked

    $resolvedPosition = $Position
    if ($resolvedPosition -lt 0 -or $resolvedPosition -gt $listBlock.Count) {
      $resolvedPosition = $listBlock.Count
    }
    $isAppend = ($resolvedPosition -eq $listBlock.Count)

    # Build the new item's content container, mirroring how the parser lays
    # out a real list item: the space after the bullet (and, for task items,
    # the space after the checkbox) is baked into the surrounding LiteralInline
    # content rather than stored in trivia.
    $container = [ContainerInline]::new()
    if ($isTask) {
      [void]$container.AppendChild([LiteralInline]::new(' '))
      $task = [TaskList]::new()
      $task.Checked = [bool]$Checked
      [void]$container.AppendChild($task)
      [void]$container.AppendChild([LiteralInline]::new(" $Text"))
    } else {
      [void]$container.AppendChild([LiteralInline]::new(" $Text"))
    }

    # A ListItemBlock that is not the last item in the list must end its
    # paragraph with an explicit LineBreakInline for the RoundtripRenderer to
    # place subsequent items on their own line.
    if (-not $isAppend) {
      $lineBreak = [LineBreakInline]::new()
      $lineBreak.NewLine = [NewLine]::LineFeed
      [void]$container.AppendChild($lineBreak)
    }

    $newItem = [ListItemBlock]::new([ListBlockParser]::new())
    $newItem.Column = 0
    $newPara = [ParagraphBlock]::new([ParagraphBlockParser]::new())
    $newPara.Inline = $container
    [void]$newItem.Add($newPara)

    if ($listBlock.IsOrdered) {
      if ($resolvedPosition -gt 0) {
        $newItem.Order = $listBlock[$resolvedPosition - 1].Order + 1
      } elseif ($listBlock.Count -gt 0) {
        # Inserting before the current first item; this list is not
        # renumbered - use Update-MarkdownListItemBlock for that.
        $newItem.Order = [Math]::Max(0, $listBlock[0].Order - 1)
      } else {
        $newItem.Order = 1
      }
      $newItem.SourceBullet = [StringSlice]::new($newItem.Order.ToString())
    }

    $description = "List item '$Text' at position $(if ($isAppend) { 'end' } else { $resolvedPosition })"
    if ($PSCmdlet.ShouldProcess($description, 'Add list item')) {
      # The item that was previously last now has a successor and must gain
      # its own trailing LineBreakInline - the original parse never gives the
      # true last item in a list one, since there's nothing after it.
      if ($isAppend -and $listBlock.Count -gt 0) {
        Add-MarkdigListItemLineBreak -ListItem $listBlock[$listBlock.Count - 1]
      }

      if ($isAppend) {
        [void]$listBlock.Add($newItem)
      } else {
        [void]$listBlock.Insert($resolvedPosition, $newItem)
      }

      Write-Debug "Added list item '$Text' at position $(if ($isAppend) { 'end' } else { $resolvedPosition })"

      if ($PassThru) {
        [MarkdigElement]::new($newItem, $List.Document)
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

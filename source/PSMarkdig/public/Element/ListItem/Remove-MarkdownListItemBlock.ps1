
using namespace Markdig.Syntax

function Remove-MarkdownListItemBlock {
  <#
  .SYNOPSIS
    Remove a list item from the document AST.
  .DESCRIPTION
    Removes the specified ListItemBlock from its parent ListBlock using
    Markdig's built-in Remove() helper, which handles parent/child ownership
    correctly. If removing the item empties the parent list, the (now empty)
    ListBlock is left in place - use Remove-MarkdownListBlock to remove the
    list itself.

  .EXAMPLE
    $doc | Select-MarkdownListItemBlock -Checked | Remove-MarkdownListItemBlock -Document $doc
    # Remove all checked task-list items from the document
  #>
  [Alias('Remove-MarkdownListItem')]
  [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
  param(
    # The ListItemBlock to remove, wrapped in a MarkdigElement (see ADR-0015)
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$ListItem,

    # The MarkdigDocument that contains this list item (needed to mark dirty)
    [Parameter(Mandatory)]
    [MarkdigDocument]$Document
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $rawItem = $ListItem.Element
    $inlineText = if ($null -ne $rawItem[0] -and $rawItem[0] -is [ParagraphBlock] -and $null -ne $rawItem[0].Inline) {
      $rawItem[0].Inline.ToString()
    } else { '<empty>' }
    $description = "List item '$inlineText' at line $($rawItem.Line)"

    if ($PSCmdlet.ShouldProcess($description, 'Remove list item')) {
      Write-Debug "Removing list item: $description"

      $list = $rawItem.Parent
      # ListItemBlock is itself IEnumerable, so a plain -eq comparison with it on
      # either side does PowerShell's element-wise collection comparison instead of
      # an object comparison (silently returning nothing rather than $true/$false).
      # Use ReferenceEquals to compare identity directly.
      $becomesNewLast = $null -ne $list -and $list.Count -gt 0 -and
        [object]::ReferenceEquals($list[$list.Count - 1], $rawItem)

      # Markdig's Block.Remove() handles parent/child cleanup
      $rawItem.Remove()

      # If the removed item was the last one, its predecessor is now the new
      # last item and must not end its paragraph with a LineBreakInline (the
      # RoundtripRenderer would otherwise emit a trailing blank line).
      if ($becomesNewLast -and $list.Count -gt 0) {
        Remove-MarkdigListItemLineBreak -ListItem $list[$list.Count - 1]
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

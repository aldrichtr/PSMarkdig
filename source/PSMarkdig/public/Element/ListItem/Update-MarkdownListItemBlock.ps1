
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines

function Update-MarkdownListItemBlock {
  <#
  .SYNOPSIS
    Modify an existing list item's text or task-list checked state.
  .DESCRIPTION
    Changes the text and/or Checked state of an existing ListItemBlock in the
    AST, leaving anything not specified untouched. Accepts a ListItemBlock
    from the pipeline (e.g., from Select-MarkdownListItemBlock) and a
    reference to the parent MarkdigDocument.

    Replacing -Text preserves the item's existing task-list checkbox (if any)
    and its trailing line break (if the item is not the last in its list).
    -Checked/-Unchecked only apply to items that already have a checkbox
    (created with -TaskList on Add-MarkdownListItemBlock); they have no
    effect on plain list items.

  .EXAMPLE
    $doc | Select-MarkdownListItemBlock -Unchecked | Update-MarkdownListItemBlock -Checked -Document $doc
    # Mark every unchecked task-list item as checked

  .EXAMPLE
    $doc | Select-MarkdownListItemBlock | Select-Object -First 1 | Update-MarkdownListItemBlock -Text 'Updated text' -Document $doc
    # Change the text of the first list item
  #>
  [CmdletBinding(SupportsShouldProcess)]
  param(
    # The ListItemBlock to modify
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [ListItemBlock]$ListItem,

    # The MarkdigDocument that contains this list item
    [Parameter(Mandatory)]
    [MarkdigDocument]$Document,

    # New text for the list item
    [Parameter()]
    [string]$Text,

    # Mark a task-list item as checked (no-op on a plain list item)
    [Parameter()]
    [switch]$Checked,

    # Mark a task-list item as unchecked (no-op on a plain list item)
    [Parameter()]
    [switch]$Unchecked,

    # Pass through the ListItemBlock on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $description = "List item at line $($ListItem.Line)"

    if ($PSCmdlet.ShouldProcess($description, 'Modify list item')) {
      $paragraph = $ListItem[0]

      if ($PSBoundParameters.ContainsKey('Text')) {
        if ($null -ne $paragraph -and $paragraph -is [ParagraphBlock] -and $null -ne $paragraph.Inline) {
          Write-Debug "Changing list item text to '$Text'"

          $task = Get-MarkdigListItemTask -ListItem $ListItem
          $hadTrailingLineBreak = $paragraph.Inline.LastChild -is [LineBreakInline]

          $container = [ContainerInline]::new()
          if ($null -ne $task) {
            # $task is still attached to the paragraph's current Inline tree;
            # detach it before moving it into the new container.
            $task.Remove()
            [void]$container.AppendChild([LiteralInline]::new(' '))
            [void]$container.AppendChild($task)
            [void]$container.AppendChild([LiteralInline]::new(" $Text"))
          } else {
            [void]$container.AppendChild([LiteralInline]::new(" $Text"))
          }

          if ($hadTrailingLineBreak) {
            $lineBreak = [LineBreakInline]::new()
            $lineBreak.NewLine = [NewLine]::LineFeed
            [void]$container.AppendChild($lineBreak)
          }

          $paragraph.Inline = $container
        }
      }

      if ($Checked -or $Unchecked) {
        $task = Get-MarkdigListItemTask -ListItem $ListItem
        if ($null -ne $task) {
          $task.Checked = [bool]$Checked
          Write-Debug "Set task-list item Checked = $($task.Checked)"
        } else {
          Write-Debug 'Item has no task-list checkbox; -Checked/-Unchecked had no effect'
        }
      }
    }

    if ($PassThru) {
      # ListItemBlock is a ContainerBlock (IList<Block>/IEnumerable); emitting it bare
      # would let PowerShell's pipeline unroll it into its own children.
      , $ListItem
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

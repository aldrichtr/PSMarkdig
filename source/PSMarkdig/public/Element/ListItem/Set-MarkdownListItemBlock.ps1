
using namespace Markdig.Helpers
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines
using namespace Markdig.Extensions.TaskLists

function Set-MarkdownListItemBlock {
  <#
  .SYNOPSIS
    Overwrite an existing list item's text and task-list state.
  .DESCRIPTION
    Replaces the content of an existing ListItemBlock in the AST wholesale.
    Unlike Update-MarkdownListItemBlock (which changes only the parameters
    given and leaves the rest untouched, preserving an existing checkbox),
    -Text is required here and the item's task-list checkbox is fully
    replaced according to -TaskList/-Checked - matching Set-* overwrite
    semantics (see AGENTS.md). Omitting -TaskList removes any existing
    checkbox from the item.

  .EXAMPLE
    $doc | Select-MarkdownListItemBlock | Select-Object -First 1 | Set-MarkdownListItemBlock -Text 'New text' -Document $doc
    # Replace the first list item's text, removing any task-list checkbox it had

  .EXAMPLE
    $doc | Select-MarkdownListItemBlock -TaskList | Select-Object -First 1 | Set-MarkdownListItemBlock -Text 'Buy milk' -TaskList -Checked -Document $doc
    # Replace the first task-list item's text and mark it checked
  #>
  [CmdletBinding(SupportsShouldProcess)]
  param(
    # The ListItemBlock to overwrite
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [ListItemBlock]$ListItem,

    # The MarkdigDocument that contains this list item
    [Parameter(Mandatory)]
    [MarkdigDocument]$Document,

    # The list item's text
    [Parameter(Mandatory)]
    [string]$Text,

    # Make the item a task-list item (adds a checkbox). Omitting this removes
    # any existing checkbox.
    [Parameter()]
    [switch]$TaskList,

    # Mark the task-list item as checked (implies -TaskList)
    [Parameter()]
    [switch]$Checked,

    # Pass through the ListItemBlock on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $description = "List item at line $($ListItem.Line)"
    $isTask = $TaskList -or $Checked

    if ($PSCmdlet.ShouldProcess($description, 'Set list item')) {
      Write-Debug "Setting list item text to '$Text' (TaskList=$isTask, Checked=$([bool]$Checked))"

      $paragraph = $ListItem[0]
      $hadTrailingLineBreak = $null -ne $paragraph -and $paragraph -is [ParagraphBlock] -and
        $null -ne $paragraph.Inline -and $paragraph.Inline.LastChild -is [LineBreakInline]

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

      if ($hadTrailingLineBreak) {
        $lineBreak = [LineBreakInline]::new()
        $lineBreak.NewLine = [NewLine]::LineFeed
        [void]$container.AppendChild($lineBreak)
      }

      if ($null -eq $paragraph -or $paragraph -isnot [ParagraphBlock]) {
        $paragraph = [ParagraphBlock]::new([Markdig.Parsers.ParagraphBlockParser]::new())
        [void]$ListItem.Add($paragraph)
      }
      $paragraph.Inline = $container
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

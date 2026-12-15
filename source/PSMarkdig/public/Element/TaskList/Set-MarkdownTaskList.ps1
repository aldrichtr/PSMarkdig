
function Set-MarkdownTaskList {
  <#
  .SYNOPSIS
    Overwrite an existing task-list item's text and checked state.
  .DESCRIPTION
    A thin convenience wrapper over Set-MarkdownListItemBlock -TaskList (see
    ADR-0016). Replaces the item's content wholesale - -Text is required and the
    item's Checked state is fully replaced according to -Checked - matching Set-*
    overwrite semantics (see AGENTS.md).

    Unlike Set-MarkdownListItemBlock (which removes the item's checkbox entirely
    when -TaskList is omitted), Set-MarkdownTaskList always keeps the item as a
    task-list item: the checkbox persists across the overwrite, only its checked
    state and text change. The whole point of calling this function is "this is a
    task-list item" - not "maybe make it one, maybe not."

  .EXAMPLE
    $doc | Select-MarkdownTaskList | Select-Object -First 1 | Set-MarkdownTaskList -Text 'Buy milk' -Document $doc
    # Replace the first task-list item's text, leaving it unchecked

  .EXAMPLE
    $doc | Select-MarkdownTaskList | Select-Object -First 1 | Set-MarkdownTaskList -Text 'Buy milk' -Checked -Document $doc
    # Replace the first task-list item's text and mark it checked
  #>
  [CmdletBinding(SupportsShouldProcess)]
  [OutputType([MarkdigElement])]
  param(
    # The task-list item to overwrite, wrapped in a MarkdigElement (see ADR-0015)
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$TaskItem,

    # The MarkdigDocument that contains this task-list item
    [Parameter(Mandatory)]
    [MarkdigDocument]$Document,

    # The task-list item's text
    [Parameter(Mandatory)]
    [string]$Text,

    # Mark the task-list item as checked. Omitting this defaults to unchecked.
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
    Set-MarkdownListItemBlock -ListItem $TaskItem -Document $Document -Text $Text -TaskList -Checked:$Checked -PassThru:$PassThru
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

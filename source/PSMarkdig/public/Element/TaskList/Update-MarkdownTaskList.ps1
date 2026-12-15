
function Update-MarkdownTaskList {
  <#
  .SYNOPSIS
    Modify an existing task-list item's text or checked state.
  .DESCRIPTION
    A thin convenience wrapper over Update-MarkdownListItemBlock (see ADR-0016).
    Changes the text and/or Checked state of an existing task-list item in place,
    leaving anything not specified untouched. Matches Update-* in-place semantics
    (see AGENTS.md) - use Set-MarkdownTaskList to overwrite the item wholesale.

  .EXAMPLE
    $doc | Select-MarkdownTaskList -Unchecked | Update-MarkdownTaskList -Checked -Document $doc
    # Mark every unchecked task-list item as checked

  .EXAMPLE
    $doc | Select-MarkdownTaskList | Select-Object -First 1 | Update-MarkdownTaskList -Text 'Buy milk and eggs' -Document $doc
    # Change the text of the first task-list item
  #>
  [CmdletBinding(SupportsShouldProcess)]
  [OutputType([MarkdigElement])]
  param(
    # The task-list item to modify, wrapped in a MarkdigElement (see ADR-0015)
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$TaskItem,

    # The MarkdigDocument that contains this task-list item
    [Parameter(Mandatory)]
    [MarkdigDocument]$Document,

    # New text for the task-list item
    [Parameter()]
    [string]$Text,

    # Mark the task-list item as checked
    [Parameter()]
    [switch]$Checked,

    # Mark the task-list item as unchecked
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
    $options = @{
      ListItem  = $TaskItem
      Document  = $Document
      Checked   = $Checked
      Unchecked = $Unchecked
      PassThru  = $PassThru
    }
    if ($PSBoundParameters.ContainsKey('Text')) {
      $options['Text'] = $Text
    }
    Update-MarkdownListItemBlock @options
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

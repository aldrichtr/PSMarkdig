
function ConvertTo-MarkdownTaskList {
  <#
  .SYNOPSIS
    Convert text into a detached task-list item block.
  .DESCRIPTION
    A thin convenience wrapper over ConvertTo-MarkdownListItemBlock -TaskList (see
    ADR-0016). Builds a single-item task list from the given text, parses it, and
    returns the resulting detached Markdig.Syntax.ListItemBlock with a checkbox
    already present - ready to be inserted via Add-MarkdownListBlock/
    Add-MarkdownListItemBlock/Add-MarkdownTaskList, or spliced into an AST directly.

  .EXAMPLE
    PS> $item = 'Buy milk' | ConvertTo-MarkdownTaskList

  .EXAMPLE
    PS> $item = 'Buy milk' | ConvertTo-MarkdownTaskList -Checked
  #>
  [CmdletBinding()]
  [OutputType([MarkdigElement])]
  param(
    # The task-list item's text
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [string]$Text,

    # Mark the task-list item as checked
    [Parameter()]
    [switch]$Checked,

    # An existing MarkdigDocument to use for the pipeline and context.
    # When omitted, a default pipeline is used.
    [Parameter()]
    [MarkdigDocument]$Document
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $options = @{
      Text     = $Text
      TaskList = $true
      Checked  = $Checked
    }
    if ($PSBoundParameters.ContainsKey('Document')) {
      $options['Document'] = $Document
    }
    ConvertTo-MarkdownListItemBlock @options
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

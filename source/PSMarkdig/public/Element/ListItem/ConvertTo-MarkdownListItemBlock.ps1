
using namespace Markdig.Syntax

function ConvertTo-MarkdownListItemBlock {
  <#
  .SYNOPSIS
    Convert text into a detached list item block.
  .DESCRIPTION
    Builds a single-item unordered (or task) list from the given text,
    parses it, and returns the resulting detached Markdig.Syntax.ListItemBlock.
    The returned block is not attached to any document or list - use
    Add-MarkdownListItemBlock to insert it into a ListBlock, or splice it
    into an AST directly.

  .EXAMPLE
    PS> $item = 'New Item' | ConvertTo-MarkdownListItemBlock

  .EXAMPLE
    PS> $item = 'Buy milk' | ConvertTo-MarkdownListItemBlock -TaskList -Checked
  #>
  [CmdletBinding()]
  [OutputType([MarkdigElement])]
  param(
    # The list item's text
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [string]$Text,

    # Create a task-list item (adds a checkbox)
    [Parameter()]
    [switch]$TaskList,

    # Mark the task-list item as checked (implies -TaskList)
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
    $isTask = $TaskList -or $Checked
    $marker = if ($isTask) { "[$(if ($Checked) { 'x' } else { ' ' })] " } else { '' }
    $newDocSource = "- $marker$Text"

    try {
      $options = @{ Content = $newDocSource }
      if ($Document) {
        $options['Pipeline'] = $Document.Pipeline
        $options['Context'] = $Document.Context
      }
      $newDoc = ConvertTo-MarkdigObject @options
      Remove-Variable 'options'
    } catch {
      $PSCmdlet.ThrowTerminatingError($PSItem)
    }

    if ($null -ne $newDoc) {
      try {
        $newItem = $newDoc | Select-MarkdownListItemBlock
      } catch {
        $PSCmdlet.ThrowTerminatingError($PSItem)
      }

      if ($null -ne $newItem) {
        # Detach from its (single-item) parent ListBlock, then detach that
        # list from the document - leaving the ListItemBlock itself the
        # only thing returned.
        $newItemBlock = $newItem.Element
        $newList = $newItemBlock.Parent
        $null = $newList.Remove($newItemBlock)
        $null = $newDoc.Ast.Remove($newList)

        # Detached from its throwaway parse document - there is no real owning
        # MarkdigDocument for this element, so Document is $null (see ADR-0015).
        [MarkdigElement]::new($newItemBlock, $null)
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

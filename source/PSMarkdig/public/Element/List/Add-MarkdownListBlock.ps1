
using namespace System.Management.Automation

function Add-MarkdownListBlock {
  <#
  .SYNOPSIS
    Insert a new list into a markdown document.
  .DESCRIPTION
    Builds a Markdig.Syntax.ListBlock from the given item text (by building markdown
    source text for the list and re-parsing it, then splicing the resulting block into
    the target document's AST - direct construction of ListBlock/ListItemBlock produces
    incorrectly rendered output) and inserts it into the document at the given position.
  .EXAMPLE
    PS> $doc | Add-MarkdownListBlock -Items 'First', 'Second', 'Third'
    # Appends an unordered list at the end of the document

  .EXAMPLE
    PS> $doc | Add-MarkdownListBlock -Items 'First', 'Second' -Ordered -Position 0
    # Inserts an ordered list at the very beginning
  #>
  [CmdletBinding(
    SupportsShouldProcess
  )]
  param(
    # The MarkdigDocument wrapper to modify
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigDocument]$Document,

    # The text of each list item, in order
    [Parameter(Mandatory)]
    [string[]]$Items,

    # Create an ordered (numbered) list instead of an unordered (bulleted) list
    [Parameter()]
    [switch]$Ordered,

    # The bullet character for an unordered list
    [Parameter()]
    [ValidateSet('-', '*', '+')]
    [char]$BulletType = '-',

    # The starting number for an ordered list
    [Parameter()]
    [int]$StartNumber = 1,

    # The delimiter following the number in an ordered list
    [Parameter()]
    [ValidateSet('.', ')')]
    [char]$OrderedDelimiter = '.',

    # Create a loose list (blank line between items) instead of a tight one
    [Parameter()]
    [switch]$Loose,

    # Position (0-based block index) to insert the list.
    # -1 or omitting appends at the end.
    [Parameter()]
    [int]$Position = -1,

    # Pass through the MarkdigDocument on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    try {
      $nl = switch ((Get-MarkdownLineEnding $Document)) {
        ([Markdig.Helpers.NewLine]::CarriageReturnLineFeed) { "`r`n" }
        ([Markdig.Helpers.NewLine]::CarriageReturn)         { "`r" }
        default                                             { "`n" }
      }
      $itemSeparator = if ($Loose) { $nl + $nl } else { $nl }
      $lines = for ($i = 0; $i -lt $Items.Count; $i++) {
        if ($Ordered) {
          "$($StartNumber + $i)$OrderedDelimiter $($Items[$i])"
        } else {
          "$BulletType $($Items[$i])"
        }
      }
      $newDocSource = $lines -join $itemSeparator
    } catch {
      $PSCmdlet.ThrowTerminatingError($PSItem)
    }

    try {
      $options = @{
        Content  = $newDocSource
        Pipeline = $Document.Pipeline
        Context  = $Document.Context
      }
      $newDoc = ConvertTo-MarkdigObject @options
      Remove-Variable 'options'
    } catch {
      $PSCmdlet.ThrowTerminatingError($PSItem)
    }

    if ($null -ne $newDoc) {
      try {
        $newList = $newDoc | Select-MarkdownListBlock
      } catch {
        $PSCmdlet.ThrowTerminatingError($PSItem)
      }

      if ($null -ne $newList) {
        $description = "list of $($Items.Count) item(s) at position $(if ($Position -lt 0) { 'end' } else { $Position })"
        if ($PSCmdlet.ShouldProcess($description, 'Add list')) {
          $null = $newDoc.Ast.Remove($newList.Element)
          if ($Position -lt 0 -or $Position -ge $Document.Ast.Count) {
            $Document.Ast.Add($newList.Element)
          } else {
            $Document.Ast.Insert($Position, $newList.Element)
          }

          if ($PassThru) {
            $Document
          }
        }
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

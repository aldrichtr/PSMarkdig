
using namespace Markdig.Syntax

function ConvertTo-MarkdownListBlock {
  <#
  .SYNOPSIS
    Convert item text into a detached list block.
  .DESCRIPTION
    Builds markdown source text for the given items (ordered or unordered, with the
    given bullet/delimiter/start number/looseness), parses it, and returns the
    resulting detached Markdig.Syntax.ListBlock. The returned block is not attached to
    any document - use Add-MarkdownListBlock to insert it into one, or splice it into
    an AST directly. Mirrors ConvertTo-MarkdownHeadingBlock's detached-block pattern;
    direct construction of ListBlock/ListItemBlock produces incorrectly rendered
    output, so this reparses generated source the same way Add-MarkdownListBlock does.
  .EXAMPLE
    PS> $list = ConvertTo-MarkdownListBlock -Items 'First', 'Second', 'Third'

  .EXAMPLE
    PS> $list = ConvertTo-MarkdownListBlock -Items 'First', 'Second' -Ordered -StartNumber 3
  #>
  [CmdletBinding()]
  [OutputType([Markdig.Syntax.ListBlock])]
  param(
    # The text of each list item, in order
    [Parameter(
      Mandatory,
      Position = 0
    )]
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

    # An existing MarkdigDocument to use for the pipeline and context.
    # When omitted, a default pipeline is used.
    [Parameter()]
    [MarkdigDocument]$Document
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    try {
      $nl = if ($Document) {
        switch ((Get-MarkdownLineEnding $Document)) {
          ([Markdig.Helpers.NewLine]::CarriageReturnLineFeed) { "`r`n" }
          ([Markdig.Helpers.NewLine]::CarriageReturn)         { "`r" }
          default                                             { "`n" }
        }
      } else {
        "`n"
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
        $newList = $newDoc | Select-MarkdownListBlock
      } catch {
        $PSCmdlet.ThrowTerminatingError($PSItem)
      }

      if ($null -ne $newList) {
        $null = $newDoc.Ast.Remove($newList)
        # $newList is itself IEnumerable<Block> (ListBlock : ContainerBlock : IList<Block>), so a
        # bare re-emission would be unrolled into its ListItemBlock children by PowerShell's
        # pipeline output processing. Comma-wrap to emit it as a single scalar object (ADR-0014).
        ,$newList
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

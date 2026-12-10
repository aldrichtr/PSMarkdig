
using namespace Markdig.Syntax

function Set-MarkdownListBlock {
  <#
  .SYNOPSIS
    Overwrite an existing list's items and style.
  .DESCRIPTION
    Replaces an existing ListBlock in the AST wholesale with a brand new list built
    from -Items (and -Ordered/-BulletType/-StartNumber/-OrderedDelimiter/-Loose). Unlike
    Update-MarkdownListBlock (which changes only the style properties given and leaves
    the existing items untouched), -Items is required here and the list's items are
    always replaced, matching Set-* overwrite semantics (see AGENTS.md).

    Builds the replacement by generating markdown source text for the new items and
    re-parsing it (the same reparse-and-splice approach as Add-MarkdownListBlock) rather
    than constructing ListBlock/ListItemBlock directly, then swaps it into the original
    list's position in the document.
  .EXAMPLE
    $doc | Select-MarkdownListBlock | Set-MarkdownListBlock -Items 'New one', 'New two' -Document $doc
    # Replace a list's items wholesale, keeping it unordered

  .EXAMPLE
    $doc | Select-MarkdownListBlock | Set-MarkdownListBlock -Items 'First', 'Second' -Ordered -StartNumber 1 -Document $doc
    # Replace a list's items and convert it to an ordered list
  #>
  [CmdletBinding(SupportsShouldProcess)]
  param(
    # The ListBlock to overwrite
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [ListBlock]$List,

    # The MarkdigDocument that contains this list
    [Parameter(Mandatory)]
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

    # Pass through the new ListBlock on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $position = $Document.Ast.IndexOf($List)
    if ($position -lt 0) {
      $PSCmdlet.ThrowTerminatingError(
        [System.Management.Automation.ErrorRecord]::new(
          [System.ArgumentException]::new('The given List was not found in -Document.'),
          'MarkdownListBlockNotInDocument',
          [System.Management.Automation.ErrorCategory]::InvalidArgument,
          $List
        ))
    }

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
        $description = "list of $($List.Count) item(s) at line $($List.Line)"
        if ($PSCmdlet.ShouldProcess($description, 'Set list')) {
          $null = $newDoc.Ast.Remove($newList)
          $null = $Document.Ast.Remove($List)
          $null = $Document.Ast.Insert($position, $newList)

          if ($PassThru) {
            # $newList is itself IEnumerable<Block> (ListBlock : ContainerBlock : IList<Block>), so
            # a bare re-emission would be unrolled into its ListItemBlock children by PowerShell's
            # pipeline output processing. Comma-wrap to emit it as a single scalar object (ADR-0014).
            ,$newList
          }
        }
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

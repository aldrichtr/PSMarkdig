
using namespace Markdig.Syntax

function ConvertTo-MarkdownTableBlock {
  <#
  .SYNOPSIS
    Convert header/row text into a detached table block.
  .DESCRIPTION
    Builds markdown source text for the given headers/rows/alignment (the same way
    Add-MarkdownTableBlock does, via New-MarkdownTableSource), parses it, and returns
    the resulting detached Markdig.Extensions.Tables.Table wrapped in a
    [MarkdigElement] (see ADR-0015). The returned block is not attached to any
    document - use Add-MarkdownTableBlock to insert it into one, or splice it into an
    AST directly.

    Direct construction of Table/TableRow/TableCell does render correctly (unlike
    ListBlock/ListItemBlock - see the ADR for the table family), but this still
    reparses generated source, for consistency with Add-/Set-MarkdownTableBlock and
    because ColumnDefinitions/alignment is populated correctly for free by the parser.
  .EXAMPLE
    PS> $table = ConvertTo-MarkdownTableBlock -Headers 'Name', 'Age' -Rows @('Alice', '30'), @('Bob', '25')

  .EXAMPLE
    PS> $table = ConvertTo-MarkdownTableBlock -Headers 'Name', 'Age' -Alignment 'Left', 'Right'
  #>
  [CmdletBinding()]
  [OutputType([MarkdigElement])]
  param(
    # The header row's cell text, in column order
    [Parameter(
      Mandatory,
      Position = 0
    )]
    [string[]]$Headers,

    # Each data row's cell text, in column order. Pass one array per row:
    # -Rows @('a1', 'b1'), @('a2', 'b2')
    [Parameter()]
    [string[][]]$Rows = @(),

    # Per-column alignment, in column order. Omitted columns default to no
    # explicit alignment
    [Parameter()]
    [ValidateSet('Left', 'Center', 'Right')]
    [string[]]$Alignment = @(),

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
      $newDocSource = New-MarkdownTableSource -Headers $Headers -Rows $Rows -Alignment $Alignment -NewLine $nl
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
        $newTable = $newDoc | Select-MarkdownTableBlock
      } catch {
        $PSCmdlet.ThrowTerminatingError($PSItem)
      }

      if ($null -ne $newTable) {
        $null = $newDoc.Ast.Remove($newTable.Element)
        # Detached from its throwaway parse document - there is no real owning
        # MarkdigDocument for this element, so Document is $null (see ADR-0015).
        [MarkdigElement]::new($newTable.Element, $null)
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}


using namespace Markdig.Extensions.Tables

function Set-MarkdownTableBlock {
  <#
  .SYNOPSIS
    Overwrite an existing table's rows and column alignment.
  .DESCRIPTION
    Replaces an existing Table in the AST wholesale with a brand new table built
    from -Headers/-Rows/-Alignment. Unlike Update-MarkdownTableBlock (which changes
    only the column alignment given and leaves every row untouched), -Headers is
    required here and the table's rows are always replaced, matching Set-*
    overwrite semantics (see AGENTS.md).

    Builds the replacement by generating markdown source text for the new table and
    re-parsing it (the same reparse-and-splice approach as Add-MarkdownTableBlock)
    rather than constructing Table/TableRow/TableCell directly, then swaps it into
    the original table's position in the document.
  .EXAMPLE
    $doc | Select-MarkdownTableBlock | Set-MarkdownTableBlock -Headers 'Name', 'Age' -Rows @('Alice', '30') -Document $doc
    # Replace a table's rows wholesale
  #>
  [CmdletBinding(SupportsShouldProcess)]
  [OutputType([MarkdigElement])]
  param(
    # The Table to overwrite, wrapped in a MarkdigElement (see ADR-0015)
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$Table,

    # The MarkdigDocument that contains this table
    [Parameter(Mandatory)]
    [MarkdigDocument]$Document,

    # The header row's cell text, in column order
    [Parameter(Mandatory)]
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

    # Pass through the new Table on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $oldTable = $Table.Element
    $position = $Document.Ast.IndexOf($oldTable)
    if ($position -lt 0) {
      $PSCmdlet.ThrowTerminatingError(
        [System.Management.Automation.ErrorRecord]::new(
          [System.ArgumentException]::new('The given Table was not found in -Document.'),
          'MarkdownTableBlockNotInDocument',
          [System.Management.Automation.ErrorCategory]::InvalidArgument,
          $oldTable
        ))
    }

    try {
      $newDocSource = New-MarkdownTableSource -Headers $Headers -Rows $Rows -Alignment $Alignment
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
        $newTable = $newDoc | Select-MarkdownTableBlock
      } catch {
        $PSCmdlet.ThrowTerminatingError($PSItem)
      }

      if ($null -ne $newTable) {
        $description = "table of $($oldTable.Count) row(s) at line $($oldTable.Line)"
        if ($PSCmdlet.ShouldProcess($description, 'Set table')) {
          $null = $newDoc.Ast.Remove($newTable.Element)
          $null = $Document.Ast.Remove($oldTable)
          $null = $Document.Ast.Insert($position, $newTable.Element)

          if ($PassThru) {
            [MarkdigElement]::new($newTable.Element, $Document)
          }
        }
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

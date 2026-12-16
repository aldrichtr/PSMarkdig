
using namespace Markdig.Extensions.Tables

function Update-MarkdownTableBlock {
  <#
  .SYNOPSIS
    Modify an existing table's column alignment in place.
  .DESCRIPTION
    Changes the alignment of one or more columns on an existing Table in the AST,
    leaving the table's rows/cells and every other column untouched. Accepts a Table
    from the pipeline (e.g., from Select-MarkdownTableBlock).

    Unlike Set-MarkdownTableBlock/ConvertTo-MarkdownTableBlock (which build a brand new
    table by reparsing generated markdown source), this mutates the existing Table's
    ColumnDefinitions directly - the only structural thing a table's row/cell content
    does not already capture on its own.
  .EXAMPLE
    $doc | Select-MarkdownTableBlock | Update-MarkdownTableBlock -Alignment 'Center', 'Right'
    # Set the first two columns' alignment, leaving any other column and all rows alone

  .EXAMPLE
    $doc | Select-MarkdownTableBlock | Update-MarkdownTableBlock -ColumnIndex 1 -Alignment 'Left'
    # Change only the second column's alignment
  #>
  [CmdletBinding(SupportsShouldProcess)]
  [OutputType([MarkdigElement])]
  param(
    # The Table to modify, wrapped in a MarkdigElement (see ADR-0015)
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$Table,

    # Alignment to apply, in column order. When -ColumnIndex is also given, exactly
    # one value is expected and it applies to that single column.
    [Parameter(Mandatory)]
    [AllowEmptyCollection()]
    [ValidateSet('Left', 'Center', 'Right', 'None')]
    [string[]]$Alignment,

    # Apply -Alignment to a single column at this 0-based index instead of to the
    # columns in order starting at 0
    [Parameter()]
    [int]$ColumnIndex = -1,

    # Pass through the Table on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $tableBlock = $Table.Element
    $description = "table of $($tableBlock.Count) row(s) at line $($tableBlock.Line)"

    if ($PSCmdlet.ShouldProcess($description, 'Modify table')) {
      $columnCount = if ($tableBlock.Count -gt 0) { $tableBlock[0].Count } else { 0 }

      # Grow ColumnDefinitions to cover every column a row actually has - the parser
      # only populates one entry per separator-row cell, which can be fewer than the
      # widest data row.
      while ($tableBlock.ColumnDefinitions.Count -lt $columnCount) {
        $tableBlock.ColumnDefinitions.Add([TableColumnDefinition]::new())
      }

      if ($ColumnIndex -ge 0) {
        if ($Alignment.Count -ne 1) {
          $PSCmdlet.ThrowTerminatingError(
            [System.Management.Automation.ErrorRecord]::new(
              [System.ArgumentException]::new('-Alignment must contain exactly one value when -ColumnIndex is given.'),
              'MarkdownTableBlockColumnIndexAlignmentMismatch',
              [System.Management.Automation.ErrorCategory]::InvalidArgument,
              $tableBlock
            ))
        }
        if ($ColumnIndex -ge $tableBlock.ColumnDefinitions.Count) {
          $PSCmdlet.ThrowTerminatingError(
            [System.Management.Automation.ErrorRecord]::new(
              [System.ArgumentException]::new("-ColumnIndex $ColumnIndex is out of range for a table with $($tableBlock.ColumnDefinitions.Count) column(s)."),
              'MarkdownTableBlockColumnIndexOutOfRange',
              [System.Management.Automation.ErrorCategory]::InvalidArgument,
              $tableBlock
            ))
        }
        $align = $Alignment[0]
        $tableBlock.ColumnDefinitions[$ColumnIndex].Alignment = if ($align -eq 'None') { $null } else { $align -as [TableColumnAlign] }
        Write-Debug "Set column $ColumnIndex alignment to $align"
      } else {
        for ($i = 0; $i -lt $Alignment.Count -and $i -lt $tableBlock.ColumnDefinitions.Count; $i++) {
          $align = $Alignment[$i]
          $tableBlock.ColumnDefinitions[$i].Alignment = if ($align -eq 'None') { $null } else { $align -as [TableColumnAlign] }
          Write-Debug "Set column $i alignment to $align"
        }
      }
    }

    if ($PassThru) {
      [MarkdigElement]::new($tableBlock, $Table.Document)
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

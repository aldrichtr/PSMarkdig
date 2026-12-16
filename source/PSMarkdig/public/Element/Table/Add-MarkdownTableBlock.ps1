
using namespace Markdig.Syntax
using namespace Markdig.Extensions.Tables

function Add-MarkdownTableBlock {
  <#
  .SYNOPSIS
    Insert a new table into a markdown document.
  .DESCRIPTION
    Builds a Markdig.Extensions.Tables.Table from the given header/row text (by building
    markdown source text for the table and re-parsing it, then splicing the resulting block
    into the target document's AST - the same reparse-and-splice approach
    Add-MarkdownListBlock uses, rather than constructing Table/TableRow/TableCell directly)
    and inserts it into the document at the given position.
  .EXAMPLE
    PS> $doc | Add-MarkdownTableBlock -Headers 'Name', 'Age' -Rows @('Alice', '30'), @('Bob', '25')
    # Appends a table at the end of the document

  .EXAMPLE
    PS> $doc | Add-MarkdownTableBlock -Headers 'Name', 'Age' -Rows @('Alice', '30') -Alignment 'Left', 'Right' -Position 0
    # Inserts a right-aligned-Age table at the very beginning
  #>
  [CmdletBinding(
    SupportsShouldProcess
  )]
  [OutputType([MarkdigElement])]
  param(
    # The MarkdigDocument wrapper to modify
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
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

    # Position (0-based block index) to insert the table.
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
        $description = "table of $($Rows.Count) row(s) at position $(if ($Position -lt 0) { 'end' } else { $Position })"
        if ($PSCmdlet.ShouldProcess($description, 'Add table')) {
          $null = $newDoc.Ast.Remove($newTable.Element)
          if ($Position -lt 0 -or $Position -ge $Document.Ast.Count) {
            $Document.Ast.Add($newTable.Element)
          } else {
            $Document.Ast.Insert($Position, $newTable.Element)
          }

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

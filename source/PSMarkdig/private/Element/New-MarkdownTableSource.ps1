
function New-MarkdownTableSource {
  <#
  .SYNOPSIS
    Build GFM pipe-table markdown source text from header/row/alignment data.
  .DESCRIPTION
    Shared by Add-MarkdownTableBlock, Set-MarkdownTableBlock, and
    ConvertTo-MarkdownTableBlock, each of which build a table by generating
    source text and re-parsing it (direct Table/TableRow/TableCell
    construction is possible - see ADR for the table family - but reparsing
    is kept for consistency with the ListBlock family and because it is the
    simplest way to get Table.ColumnDefinitions/alignment populated
    correctly from a single header separator row).

    Any literal pipe character ('|') in a header or cell's text is escaped
    ('\|') so it round-trips as table content rather than a new column
    boundary.
  #>
  [CmdletBinding()]
  [OutputType([string])]
  param(
    # The header row's cell text, in column order
    [Parameter(Mandatory)]
    [string[]]$Headers,

    # Each data row's cell text, in column order
    [Parameter()]
    [string[][]]$Rows = @(),

    # Per-column alignment ('Left', 'Center', 'Right'), in column order
    [Parameter()]
    [string[]]$Alignment = @(),

    # Line ending to join rows with. Defaults to a bare line feed.
    [Parameter()]
    [string]$NewLine = "`n"
  )
  process {
    $escape = { param($text) $text -replace '\|', '\|' }

    $headerLine = '| ' + (($Headers | ForEach-Object { & $escape $_ }) -join ' | ') + ' |'

    $separatorCells = for ($i = 0; $i -lt $Headers.Count; $i++) {
      $align = if ($i -lt $Alignment.Count) { $Alignment[$i] } else { $null }
      switch ($align) {
        'Left' { ':---' }
        'Right' { '---:' }
        'Center' { ':---:' }
        default { '---' }
      }
    }
    $separatorLine = '| ' + ($separatorCells -join ' | ') + ' |'

    $rowLines = foreach ($row in $Rows) {
      '| ' + (($row | ForEach-Object { & $escape $_ }) -join ' | ') + ' |'
    }

    (@($headerLine, $separatorLine) + @($rowLines)) -join $NewLine
  }
}

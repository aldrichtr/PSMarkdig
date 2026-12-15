
Describe 'Select-MarkdownTableCellBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = @"
| Header A | Header B | Header C |
| --- | --- | --- |
| cell 1 | cell 2 | cell 3 |
| cell 4 | cell 5 | cell 6 |
"@
    $doc = Import-Markdown -Content $markdown
  }

  Context 'When getting all table cells' {
    It 'Should return all cells wrapped as MarkdigElement' {
      $cells = $doc | Select-MarkdownTableCellBlock
      @($cells).Count | Should-Be 9
      $cells | Should-All { $_ -is [MarkdigElement] -and $_.Element -is [Markdig.Extensions.Tables.TableCell] }
    }
  }

  Context 'When scoped to a single TableRow' {
    It 'Should return only cells from that row' {
      $row = $doc | Select-MarkdownTableRowBlock -Header
      $cells = Select-MarkdownTableCellBlock -Element $row
      @($cells).Count | Should-Be 3
    }
  }

  Context 'ColumnIndex is computed from position (parser leaves it -1)' {
    It 'Should stamp 0-based ColumnIndex on each cell in row order' {
      $row = $doc | Select-MarkdownTableRowBlock -Header
      $cells = @(Select-MarkdownTableCellBlock -Element $row)
      $cells[0].Element.ColumnIndex | Should-Be 0
      $cells[1].Element.ColumnIndex | Should-Be 1
      $cells[2].Element.ColumnIndex | Should-Be 2
    }
  }

  Context 'When filtering by column index' {
    It 'Should return only cells at the given ColumnIndex' {
      $cells = @($doc | Select-MarkdownTableCellBlock -ColumnIndex 1)
      $cells.Count | Should-Be 3
      $cells | Should-All { $_.Element.ColumnIndex -eq 1 }
    }
  }

  Context 'When document has no tables' {
    It 'Should return nothing' {
      $noTableDoc = Import-Markdown -Content 'Just a paragraph.'
      $result = $noTableDoc | Select-MarkdownTableCellBlock
      $result | Should-BeNull
    }
  }

  Context 'When using the Select-MarkdownTableCell alias' {
    It 'Should behave the same as Select-MarkdownTableCellBlock' {
      $cells = $doc | Select-MarkdownTableCell
      @($cells).Count | Should-Be 9
    }
  }
}

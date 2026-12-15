
Describe 'ConvertFrom-MarkdownTableCellBlock' -Tags @('unit') {
  Context 'When converting a cell' {
    It 'Should return Text and ColumnIndex' {
      $doc = Import-Markdown -Content "| A | B |`n| --- | --- |`n| 1 | 2 |"
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $cells = @(Select-MarkdownTableCellBlock -Element $row)
      $info = $cells[1] | ConvertFrom-MarkdownTableCellBlock

      $info.Text | Should-Be '2'
      $info.ColumnIndex | Should-Be 1
    }

    It 'Should return a PSCustomObject by default' {
      $doc = Import-Markdown -Content "| A |`n| --- |`n| 1 |"
      $cell = @($doc | Select-MarkdownTableCellBlock)[0]
      $info = $cell | ConvertFrom-MarkdownTableCellBlock
      Should-HaveType -Actual $info -Expected ([PSCustomObject])
    }

    It 'Should return a hashtable for -AsHashtable' {
      $doc = Import-Markdown -Content "| A |`n| --- |`n| 1 |"
      $cell = @($doc | Select-MarkdownTableCellBlock)[0]
      $info = $cell | ConvertFrom-MarkdownTableCellBlock -AsHashtable
      Should-HaveType -Actual $info -Expected ([hashtable])
    }

    It 'Should return ColumnSpan and RowSpan' {
      $doc = Import-Markdown -Content "| A |`n| --- |`n| 1 |"
      $cell = @($doc | Select-MarkdownTableCellBlock)[0]
      $info = $cell | ConvertFrom-MarkdownTableCellBlock
      $info.ColumnSpan | Should-Be 1
      $info.RowSpan | Should-Be 1
    }
  }

  Context 'When a cell contains a link' {
    It 'Should recreate the link markdown by default' {
      $doc = Import-Markdown -Content "| A |`n| --- |`n| [text](http://example.com) |"
      $cell = @($doc | Select-MarkdownTableCellBlock -ColumnIndex 0)[1]
      $info = $cell | ConvertFrom-MarkdownTableCellBlock
      $info.Text | Should-Be '[text](http://example.com)'
    }

    It 'Should return the link text only for -NoLink' {
      $doc = Import-Markdown -Content "| A |`n| --- |`n| [text](http://example.com) |"
      $cell = @($doc | Select-MarkdownTableCellBlock -ColumnIndex 0)[1]
      $info = $cell | ConvertFrom-MarkdownTableCellBlock -NoLink
      $info.Text | Should-Be 'text'
    }
  }
}

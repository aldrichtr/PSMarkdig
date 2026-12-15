
Describe 'ConvertFrom-MarkdownTableRowBlock' -Tags @('unit') {
  Context 'When converting a header row' {
    It 'Should return IsHeader and Cells' {
      $doc = Import-Markdown -Content "| A | B |`n| --- | --- |`n| 1 | 2 |"
      $header = $doc | Select-MarkdownTableRowBlock -Header
      $info = $header | ConvertFrom-MarkdownTableRowBlock

      $info.IsHeader | Should-BeTrue
      ($info.Cells -join ',') | Should-Be 'A,B'
    }

    It 'Should return a PSCustomObject by default' {
      $doc = Import-Markdown -Content "| A |`n| --- |`n| 1 |"
      $row = $doc | Select-MarkdownTableRowBlock -Header
      $info = $row | ConvertFrom-MarkdownTableRowBlock
      Should-HaveType -Actual $info -Expected ([PSCustomObject])
    }

    It 'Should return a hashtable for -AsHashtable' {
      $doc = Import-Markdown -Content "| A |`n| --- |`n| 1 |"
      $row = $doc | Select-MarkdownTableRowBlock -Header
      $info = $row | ConvertFrom-MarkdownTableRowBlock -AsHashtable
      Should-HaveType -Actual $info -Expected ([hashtable])
    }
  }

  Context 'When converting a data row' {
    It 'Should return IsHeader = $false and Cells' {
      $doc = Import-Markdown -Content "| A |`n| --- |`n| 1 |"
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $info = $row | ConvertFrom-MarkdownTableRowBlock

      $info.IsHeader | Should-BeFalse
      ($info.Cells -join ',') | Should-Be '1'
    }
  }

  Context 'When a cell contains a link' {
    It 'Should recreate the link markdown by default' {
      $doc = Import-Markdown -Content "| A |`n| --- |`n| [text](http://example.com) |"
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $info = $row | ConvertFrom-MarkdownTableRowBlock
      $info.Cells[0] | Should-Be '[text](http://example.com)'
    }

    It 'Should return the link text only for -NoLink' {
      $doc = Import-Markdown -Content "| A |`n| --- |`n| [text](http://example.com) |"
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $info = $row | ConvertFrom-MarkdownTableRowBlock -NoLink
      $info.Cells[0] | Should-Be 'text'
    }
  }
}

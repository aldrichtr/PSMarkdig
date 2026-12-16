
Describe 'Set-MarkdownTableRowBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = "| A | B |`n| --- | --- |`n| 1 | 2 |"
  }

  Context 'When overwriting a row''s cells wholesale' {
    It 'Should replace every cell and keep rendering correct' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      Set-MarkdownTableRowBlock -Row $row -Cells 'X', 'Y' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| X \| Y \|'
      $rendered | Should-NotMatchString '\| 1 \| 2 \|'
    }
  }

  Context 'When the new row has more cells than the table''s ColumnDefinitions' {
    It 'Should grow ColumnDefinitions to match' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      Set-MarkdownTableRowBlock -Row $row -Cells 'X', 'Y', 'Z' -Confirm:$false

      $table = $doc | Select-MarkdownTableBlock
      $table.Element.ColumnDefinitions.Count | Should-Be 3
    }
  }

  Context 'When -Header is given' {
    It 'Should mark the row as a header row' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      Set-MarkdownTableRowBlock -Row $row -Cells 'X', 'Y' -Header -Confirm:$false

      $row.Element.IsHeader | Should-BeTrue
    }
  }

  Context 'When -PassThru is given' {
    It 'Should return a MarkdigElement wrapping the modified TableRow' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $result = Set-MarkdownTableRowBlock -Row $row -Cells 'X', 'Y' -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Extensions.Tables.TableRow])
    }
  }

  Context 'When -WhatIf is given' {
    It 'Should not modify the row' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      Set-MarkdownTableRowBlock -Row $row -Cells 'X', 'Y' -WhatIf

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| 1 \| 2 \|'
    }
  }
}


Describe 'Update-MarkdownTableRowBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = "| A | B | C |`n| --- | --- | --- |`n| 1 | 2 | 3 |"
  }

  Context 'When updating specific cells by index' {
    It 'Should change only the given columns, leaving others untouched' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      Update-MarkdownTableRowBlock -Row $row -Cells @{ 0 = 'X'; 2 = 'Z' } -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| X \| 2 \| Z \|'
    }

    It 'Should skip an out-of-range column index without throwing' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      Update-MarkdownTableRowBlock -Row $row -Cells @{ 9 = 'nope' } -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| 1 \| 2 \| 3 \|'
    }
  }

  Context 'When toggling header state' {
    It 'Should mark a data row as a header row' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      Update-MarkdownTableRowBlock -Row $row -Header -Confirm:$false

      $row.Element.IsHeader | Should-BeTrue
    }

    It 'Should mark a header row as a data row' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -Header
      Update-MarkdownTableRowBlock -Row $row -DataRow -Confirm:$false

      $row.Element.IsHeader | Should-BeFalse
    }
  }

  Context 'When -PassThru is given' {
    It 'Should return a MarkdigElement wrapping the modified TableRow' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $result = Update-MarkdownTableRowBlock -Row $row -Cells @{ 0 = 'X' } -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Extensions.Tables.TableRow])
    }
  }

  Context 'When -WhatIf is given' {
    It 'Should not change the cell text' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      Update-MarkdownTableRowBlock -Row $row -Cells @{ 0 = 'X' } -WhatIf

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| 1 \| 2 \| 3 \|'
    }
  }
}

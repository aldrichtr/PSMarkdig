
Describe 'Remove-MarkdownTableRowBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = "| A | B |`n| --- | --- |`n| 1 | 2 |`n| 3 | 4 |"
  }

  Context 'When removing a single row' {
    It 'Should remove only the targeted row' {
      $doc = Import-Markdown -Content $markdown
      $rows = @($doc | Select-MarkdownTableRowBlock -DataRow)
      $rows[0] | Remove-MarkdownTableRowBlock -Confirm:$false

      $remaining = @($doc | Select-MarkdownTableRowBlock -DataRow)
      $remaining.Count | Should-Be 1

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-NotMatchString '\| 1 \| 2 \|'
      $rendered | Should-MatchString '\| 3 \| 4 \|'
    }
  }

  Context 'When removing all data rows' {
    It 'Should leave only the header row' {
      $doc = Import-Markdown -Content $markdown
      $doc | Select-MarkdownTableRowBlock -DataRow | Remove-MarkdownTableRowBlock -Confirm:$false

      $table = $doc | Select-MarkdownTableBlock
      $table.Element.Count | Should-Be 1
    }
  }

  Context 'When using the Remove-MarkdownTableRow alias' {
    It 'Should behave the same as Remove-MarkdownTableRowBlock' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -Header
      $row | Remove-MarkdownTableRow -Confirm:$false

      $table = $doc | Select-MarkdownTableBlock
      $table.Element.Count | Should-Be 2
    }
  }

  Context 'When -WhatIf is given' {
    It 'Should not remove the row' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -Header
      $row | Remove-MarkdownTableRowBlock -WhatIf

      $table = $doc | Select-MarkdownTableBlock
      $table.Element.Count | Should-Be 3
    }
  }
}

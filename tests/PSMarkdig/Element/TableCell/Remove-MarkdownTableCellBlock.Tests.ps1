
Describe 'Remove-MarkdownTableCellBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = "| A | B | C |`n| --- | --- | --- |`n| 1 | 2 | 3 |"
  }

  Context 'When removing a single cell' {
    It 'Should remove only the targeted cell' {
      $doc = Import-Markdown -Content $markdown
      $cells = @($doc | Select-MarkdownTableCellBlock -ColumnIndex 1)
      $cells | Where-Object { -not $_.Element.Parent.IsHeader } | Remove-MarkdownTableCellBlock -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| 1 \| 3 \|'
      $rendered | Should-NotMatchString '\| 1 \| 2 \| 3 \|'
    }
  }

  Context 'When using the Remove-MarkdownTableCell alias' {
    It 'Should behave the same as Remove-MarkdownTableCellBlock' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $cell = @(Select-MarkdownTableCellBlock -Element $row)[0]
      $cell | Remove-MarkdownTableCell -Confirm:$false

      $row.Element.Count | Should-Be 2
    }
  }

  Context 'When -WhatIf is given' {
    It 'Should not remove the cell' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $cell = @(Select-MarkdownTableCellBlock -Element $row)[0]
      $cell | Remove-MarkdownTableCellBlock -WhatIf

      $row.Element.Count | Should-Be 3
    }
  }
}

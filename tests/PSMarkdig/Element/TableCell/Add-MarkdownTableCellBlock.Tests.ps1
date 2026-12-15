
Describe 'Add-MarkdownTableCellBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = "| A | B |`n| --- | --- |`n| 1 | 2 |"
  }

  Context 'When appending a cell' {
    It 'Should add the new cell at the end of the row and render correctly' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      Add-MarkdownTableCellBlock -Row $row -Text 'NEW' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| 1 \| 2 \| NEW \|'
    }

    It 'Should grow the owning Table''s ColumnDefinitions' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      Add-MarkdownTableCellBlock -Row $row -Text 'NEW' -Confirm:$false

      $table = $doc | Select-MarkdownTableBlock
      $table.Element.ColumnDefinitions.Count | Should-Be 3
    }

    It 'Should return a MarkdigElement wrapping a TableCell when -PassThru is given' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $result = Add-MarkdownTableCellBlock -Row $row -Text 'p' -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Extensions.Tables.TableCell])
    }
  }

  Context 'When inserting at a specific position' {
    It 'Should insert the cell at the given index' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      Add-MarkdownTableCellBlock -Row $row -Text 'FIRST' -Position 0 -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| FIRST \| 1 \| 2 \|'
    }
  }

  Context 'When -WhatIf is given' {
    It 'Should not modify the row' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      Add-MarkdownTableCellBlock -Row $row -Text 'NEW' -WhatIf

      $row.Element.Count | Should-Be 2
    }
  }

  Context 'When using the Add-MarkdownTableCell alias' {
    It 'Should behave the same as Add-MarkdownTableCellBlock' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      Add-MarkdownTableCell -Row $row -Text 'NEW' -Confirm:$false

      $row.Element.Count | Should-Be 3
    }
  }
}

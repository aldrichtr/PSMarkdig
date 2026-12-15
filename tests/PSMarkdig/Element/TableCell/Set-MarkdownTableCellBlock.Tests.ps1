
Describe 'Set-MarkdownTableCellBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = "| A | B |`n| --- | --- |`n| 1 | 2 |"
  }

  Context 'When overwriting a cell''s text' {
    It 'Should replace the content and keep rendering correct' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $cell = @(Select-MarkdownTableCellBlock -Element $row)[0]
      Set-MarkdownTableCellBlock -Cell $cell -Text 'NEW' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| NEW \| 2 \|'
    }
  }

  Context 'When setting ColumnSpan/RowSpan' {
    It 'Should update the AST properties' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $cell = @(Select-MarkdownTableCellBlock -Element $row)[0]
      Set-MarkdownTableCellBlock -Cell $cell -Text 'NEW' -ColumnSpan 2 -RowSpan 3 -Confirm:$false

      $cell.Element.ColumnSpan | Should-Be 2
      $cell.Element.RowSpan | Should-Be 3
    }

    It 'Should leave ColumnSpan/RowSpan untouched when not given' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $cell = @(Select-MarkdownTableCellBlock -Element $row)[0]
      $originalSpan = $cell.Element.ColumnSpan
      Set-MarkdownTableCellBlock -Cell $cell -Text 'NEW' -Confirm:$false

      $cell.Element.ColumnSpan | Should-Be $originalSpan
    }
  }

  Context 'When -PassThru is given' {
    It 'Should return a MarkdigElement wrapping the modified TableCell' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $cell = @(Select-MarkdownTableCellBlock -Element $row)[0]
      $result = Set-MarkdownTableCellBlock -Cell $cell -Text 'NEW' -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Extensions.Tables.TableCell])
    }
  }

  Context 'When -WhatIf is given' {
    It 'Should not modify the cell' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $cell = @(Select-MarkdownTableCellBlock -Element $row)[0]
      Set-MarkdownTableCellBlock -Cell $cell -Text 'NEW' -WhatIf

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| 1 \| 2 \|'
    }
  }
}

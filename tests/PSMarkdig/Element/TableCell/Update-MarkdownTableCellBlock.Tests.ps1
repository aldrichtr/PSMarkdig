
Describe 'Update-MarkdownTableCellBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = "| A | B |`n| --- | --- |`n| 1 | 2 |"
  }

  Context 'When updating a cell''s text' {
    It 'Should change only that cell''s content' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $cell = @(Select-MarkdownTableCellBlock -Element $row)[0]
      Update-MarkdownTableCellBlock -Cell $cell -Text 'NEW' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| NEW \| 2 \|'
    }
  }

  Context 'When -PassThru is given' {
    It 'Should return a MarkdigElement wrapping the modified TableCell' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $cell = @(Select-MarkdownTableCellBlock -Element $row)[0]
      $result = Update-MarkdownTableCellBlock -Cell $cell -Text 'NEW' -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Extensions.Tables.TableCell])
    }
  }

  Context 'When -WhatIf is given' {
    It 'Should not change the cell text' {
      $doc = Import-Markdown -Content $markdown
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $cell = @(Select-MarkdownTableCellBlock -Element $row)[0]
      Update-MarkdownTableCellBlock -Cell $cell -Text 'NEW' -WhatIf

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| 1 \| 2 \|'
    }
  }
}

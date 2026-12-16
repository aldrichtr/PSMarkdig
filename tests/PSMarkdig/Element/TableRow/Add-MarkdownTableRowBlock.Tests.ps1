
Describe 'Add-MarkdownTableRowBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = "| A | B |`n| --- | --- |`n| 1 | 2 |"
  }

  Context 'When appending a row' {
    It 'Should add the new row at the end and render correctly' {
      $doc = Import-Markdown -Content $markdown
      $table = $doc | Select-MarkdownTableBlock
      Add-MarkdownTableRowBlock -Table $table -Cells 'X', 'Y' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| X \| Y \|'
    }

    It 'Should return a MarkdigElement wrapping a TableRow when -PassThru is given' {
      $doc = Import-Markdown -Content $markdown
      $table = $doc | Select-MarkdownTableBlock
      $result = Add-MarkdownTableRowBlock -Table $table -Cells 'p', 'q' -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Extensions.Tables.TableRow])
    }
  }

  Context 'When inserting at a specific position' {
    It 'Should insert the row at the given index' {
      $doc = Import-Markdown -Content $markdown
      $table = $doc | Select-MarkdownTableBlock
      Add-MarkdownTableRowBlock -Table $table -Cells '0a', '0b' -Position 1 -Confirm:$false

      Should-HaveType -Actual $table.Element[1] -Expected ([Markdig.Extensions.Tables.TableRow])
      $table.Element[1].IsHeader | Should-BeFalse
      $table.Element.Count | Should-Be 3
    }
  }

  Context 'When marking the row as a header' {
    It 'Should set IsHeader on the new row' {
      $doc = Import-Markdown -Content $markdown
      $table = $doc | Select-MarkdownTableBlock
      $result = Add-MarkdownTableRowBlock -Table $table -Cells 'C', 'D' -Header -Position 0 -PassThru -Confirm:$false

      $result.Element.IsHeader | Should-BeTrue
    }
  }

  Context 'When a row is wider than any existing ColumnDefinitions' {
    It 'Should grow ColumnDefinitions to match' {
      $doc = Import-Markdown -Content $markdown
      $table = $doc | Select-MarkdownTableBlock
      Add-MarkdownTableRowBlock -Table $table -Cells 'x', 'y', 'z' -Confirm:$false

      $table.Element.ColumnDefinitions.Count | Should-Be 3
    }
  }

  Context 'When -WhatIf is given' {
    It 'Should not modify the table' {
      $doc = Import-Markdown -Content $markdown
      $table = $doc | Select-MarkdownTableBlock
      Add-MarkdownTableRowBlock -Table $table -Cells 'X', 'Y' -WhatIf

      $table.Element.Count | Should-Be 2
    }
  }

  Context 'When using the Add-MarkdownTableRow alias' {
    It 'Should behave the same as Add-MarkdownTableRowBlock' {
      $doc = Import-Markdown -Content $markdown
      $table = $doc | Select-MarkdownTableBlock
      Add-MarkdownTableRow -Table $table -Cells 'X', 'Y' -Confirm:$false

      $table.Element.Count | Should-Be 3
    }
  }
}

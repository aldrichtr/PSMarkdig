
Describe 'Select-MarkdownTableRowBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = @"
| Header A | Header B |
| --- | --- |
| cell 1 | cell 2 |
| cell 3 | cell 4 |

| X | Y |
| --- | --- |
| 5 | 6 |
"@
    $doc = Import-Markdown -Content $markdown
  }

  Context 'When getting all table rows' {
    It 'Should return all rows wrapped as MarkdigElement' {
      $rows = $doc | Select-MarkdownTableRowBlock
      @($rows).Count | Should-Be 5
      $rows | Should-All { $_ -is [MarkdigElement] -and $_.Element -is [Markdig.Extensions.Tables.TableRow] }
    }
  }

  Context 'When scoped to a single Table' {
    It 'Should return only rows from that table' {
      $table = $doc | Select-MarkdownTableBlock | Select-Object -First 1
      $rows = Select-MarkdownTableRowBlock -Element $table
      @($rows).Count | Should-Be 3
    }
  }

  Context 'When filtering by row type' {
    It 'Should return only header rows for -Header' {
      $rows = $doc | Select-MarkdownTableRowBlock -Header
      @($rows).Count | Should-Be 2
      $rows | Should-All { $_.Element.IsHeader }
    }

    It 'Should return only data rows for -DataRow' {
      $rows = $doc | Select-MarkdownTableRowBlock -DataRow
      @($rows).Count | Should-Be 3
      $rows | Should-All { -not $_.Element.IsHeader }
    }
  }

  Context 'When document has no tables' {
    It 'Should return nothing' {
      $noTableDoc = Import-Markdown -Content 'Just a paragraph.'
      $result = $noTableDoc | Select-MarkdownTableRowBlock
      $result | Should-BeNull
    }
  }

  Context 'When using the Select-MarkdownTableRow alias' {
    It 'Should behave the same as Select-MarkdownTableRowBlock' {
      $rows = $doc | Select-MarkdownTableRow
      @($rows).Count | Should-Be 5
    }
  }

  Context 'When selecting a single TableRow' {
    It 'Should return exactly one MarkdigElement when piped' {
      $table = $doc | Select-MarkdownTableBlock | Select-Object -Last 1
      $row = $table | Select-MarkdownTableRowBlock -Header
      Should-HaveType -Actual $row -Expected ([MarkdigElement])
      Should-HaveType -Actual $row.Element -Expected ([Markdig.Extensions.Tables.TableRow])
    }
  }
}

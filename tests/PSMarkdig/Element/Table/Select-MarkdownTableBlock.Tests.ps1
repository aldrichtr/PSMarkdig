
Describe 'Select-MarkdownTableBlock' -Tags @('unit') {
  BeforeAll {
    $markdownWithTable = @"
# Heading

| Header A | Header B |
| --- | :---: |
| cell 1 | cell 2 |
| cell 3 | cell 4 |

Some trailing text.
"@
    $markdownWithoutTable = @"
# No Table

Just a regular document.
"@
    $markdownWithTwoTables = @"
| A | B |
| --- | --- |
| 1 | 2 |

| C | D |
| --- | --- |
| 3 | 4 |
"@
    $docWithTable = Import-Markdown -Content $markdownWithTable
    $docWithoutTable = Import-Markdown -Content $markdownWithoutTable
    $docWithTwoTables = Import-Markdown -Content $markdownWithTwoTables
  }

  Context 'Select returns a MarkdigElement wrapper (ADR-0015)' {
    It 'Should return a MarkdigElement when piped a MarkdigDocument' {
      $wrapped = $docWithTable | Select-MarkdownTableBlock
      $wrapped | Should-NotBeNull
      Should-HaveType -Actual $wrapped -Expected ([MarkdigElement])
    }

    It 'Should wrap a Markdig.Extensions.Tables.Table (not unrolled TableRow children)' {
      $wrapped = $docWithTable | Select-MarkdownTableBlock
      Should-HaveType -Actual $wrapped.Element -Expected ([Markdig.Extensions.Tables.Table])
    }

    It 'Should return a MarkdigElement when passed as argument' {
      $wrapped = Select-MarkdownTableBlock $docWithTable
      $wrapped | Should-NotBeNull
      Should-HaveType -Actual $wrapped -Expected ([MarkdigElement])
    }

    It 'Should reflect the table rows via the wrapped Table (Count)' {
      $wrapped = $docWithTable | Select-MarkdownTableBlock
      $wrapped.Element.Count | Should-Be 3
    }

    It 'Should carry the owning MarkdigDocument' {
      $wrapped = $docWithTable | Select-MarkdownTableBlock
      [object]::ReferenceEquals($wrapped.Document, $docWithTable) | Should-BeTrue
    }
  }

  Context 'When document has no table' {
    It 'Should return null' {
      $table = $docWithoutTable | Select-MarkdownTableBlock
      $table | Should-BeNull
    }
  }

  Context 'When document has multiple tables' {
    It 'Should return each Table as a separate MarkdigElement, not a combined/unrolled array of rows' {
      $tables = $docWithTwoTables | Select-MarkdownTableBlock
      @($tables).Count | Should-Be 2
      $tables | Should-All { $_ -is [MarkdigElement] -and $_.Element -is [Markdig.Extensions.Tables.Table] }
    }
  }

  Context 'Backward compatibility with raw MarkdownDocument' {
    It 'Should accept a raw MarkdownDocument as argument' {
      $wrapped = Select-MarkdownTableBlock $docWithTable.Ast
      $wrapped | Should-NotBeNull
      Should-HaveType -Actual $wrapped -Expected ([MarkdigElement])
      Should-HaveType -Actual $wrapped.Element -Expected ([Markdig.Extensions.Tables.Table])
    }
  }

  Context 'When using the Select-MarkdownTable alias' {
    It 'Should behave the same as Select-MarkdownTableBlock' {
      $wrapped = $docWithTable | Select-MarkdownTable
      Should-HaveType -Actual $wrapped -Expected ([MarkdigElement])
    }
  }
}

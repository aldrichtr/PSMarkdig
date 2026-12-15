
Describe 'Update-MarkdownTableBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = "| A | B | C |`n| --- | --- | --- |`n| 1 | 2 | 3 |"
  }

  Context 'When updating all columns in order' {
    It 'Should apply alignment per column and keep rows unchanged' {
      $doc = Import-Markdown -Content $markdown
      $table = $doc | Select-MarkdownTableBlock
      Update-MarkdownTableBlock -Table $table -Alignment 'Left', 'Center' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| :--- \| :---: \| --- \|'
      $rendered | Should-MatchString '\| 1 \| 2 \| 3 \|'
    }
  }

  Context 'When updating a single column by index' {
    It 'Should change only that column''s alignment' {
      $doc = Import-Markdown -Content $markdown
      $table = $doc | Select-MarkdownTableBlock
      Update-MarkdownTableBlock -Table $table -ColumnIndex 2 -Alignment 'Right' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| --- \| --- \| ---: \|'
    }

    It 'Should throw when -ColumnIndex is out of range' {
      $doc = Import-Markdown -Content $markdown
      $table = $doc | Select-MarkdownTableBlock
      { Update-MarkdownTableBlock -Table $table -ColumnIndex 9 -Alignment 'Right' -Confirm:$false } | Should-Throw
    }
  }

  Context 'When -PassThru is given' {
    It 'Should return a MarkdigElement wrapping the modified Table' {
      $doc = Import-Markdown -Content $markdown
      $table = $doc | Select-MarkdownTableBlock
      $result = Update-MarkdownTableBlock -Table $table -Alignment 'Center' -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Extensions.Tables.Table])
    }
  }

  Context 'When -WhatIf is given' {
    It 'Should not change the alignment' {
      $doc = Import-Markdown -Content $markdown
      $table = $doc | Select-MarkdownTableBlock
      Update-MarkdownTableBlock -Table $table -Alignment 'Center' -WhatIf

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| --- \| --- \| --- \|'
    }
  }
}

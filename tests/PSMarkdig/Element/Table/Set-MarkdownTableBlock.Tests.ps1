
Describe 'Set-MarkdownTableBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = "# Heading`n`n| A | B |`n| --- | --- |`n| 1 | 2 |"
  }

  Context 'When overwriting a table''s rows wholesale' {
    It 'Should replace the headers/rows and keep rendering correct' {
      $doc = Import-Markdown -Content $markdown
      $table = $doc | Select-MarkdownTableBlock
      Set-MarkdownTableBlock -Table $table -Document $doc -Headers 'X', 'Y', 'Z' -Rows @(, @('a', 'b', 'c')) -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '# Heading'
      $rendered | Should-MatchString '\| X \| Y \| Z \|'
      $rendered | Should-MatchString '\| a \| b \| c \|'
      $rendered | Should-NotMatchString '\| 1 \| 2 \|'
    }
  }

  Context 'When overwriting with new alignment' {
    It 'Should apply the new alignment' {
      $doc = Import-Markdown -Content $markdown
      $table = $doc | Select-MarkdownTableBlock
      Set-MarkdownTableBlock -Table $table -Document $doc -Headers 'A' -Rows @(, @('1')) -Alignment 'Right' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| ---: \|'
    }
  }

  Context 'When the Table is not found in -Document' {
    It 'Should throw' {
      $doc = Import-Markdown -Content $markdown
      $otherDoc = Import-Markdown -Content $markdown
      $table = $otherDoc | Select-MarkdownTableBlock
      { Set-MarkdownTableBlock -Table $table -Document $doc -Headers 'A' -Confirm:$false } | Should-Throw
    }
  }

  Context 'When -PassThru is given' {
    It 'Should return a MarkdigElement wrapping the new Table' {
      $doc = Import-Markdown -Content $markdown
      $table = $doc | Select-MarkdownTableBlock
      $result = Set-MarkdownTableBlock -Table $table -Document $doc -Headers 'A' -Rows @(, @('1')) -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Extensions.Tables.Table])
    }
  }

  Context 'When -WhatIf is given' {
    It 'Should not modify the document' {
      $doc = Import-Markdown -Content $markdown
      $table = $doc | Select-MarkdownTableBlock
      Set-MarkdownTableBlock -Table $table -Document $doc -Headers 'X' -Rows @(, @('y')) -WhatIf

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| A \| B \|'
    }
  }
}

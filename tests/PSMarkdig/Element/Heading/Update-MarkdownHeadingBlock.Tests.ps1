
Describe 'Update-MarkdownHeadingBlock' -Tags @('unit', 'Heading') {
  BeforeAll {
    $markdown = @"
# Original Title

## Section One

Content.

## Section Two
"@
  }

  Context 'When changing the level' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $h2 = $doc | Select-MarkdownHeadingBlock -Level 2 | Select-Object -First 1
      $h2 | Update-MarkdownHeadingBlock -Level 3 -Document $doc
    }

    It 'Should change the heading level' {
      $h2.Level | Should-Be 3
    }

    It 'Should update HeaderCharCount' {
      $h2.HeaderCharCount | Should-Be 3
    }
  }

  Context 'When changing the text' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $h1 = $doc | Select-MarkdownHeadingBlock -Level 1 | Select-Object -First 1
      $h1 | Update-MarkdownHeadingBlock -Text 'Updated Title' -Document $doc
    }

    It 'Should change the inline text' {
      $h1 | ConvertFrom-MarkdownHeadingBlock | Should-Be 'Updated Title'
    }
  }

  Context 'When changing only the level, text left untouched' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $h2 = $doc | Select-MarkdownHeadingBlock -Level 2 | Select-Object -First 1
      $originalText = $h2 | ConvertFrom-MarkdownHeadingBlock
      $h2 | Update-MarkdownHeadingBlock -Level 3 -Document $doc
    }

    It 'Should not change the heading text' {
      $h2 | ConvertFrom-MarkdownHeadingBlock | Should-Be $originalText
    }
  }

  Context 'When changing both level and text' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $heading = $doc | Select-MarkdownHeadingBlock -Level 2 | Select-Object -First 1
      $heading | Update-MarkdownHeadingBlock -Level 4 -Text 'New Text' -Document $doc
    }

    It 'Should update both level and text' {
      $heading.Level | Should-Be 4
      $heading | ConvertFrom-MarkdownHeadingBlock | Should-Be 'New Text'
    }
  }

  Context 'Roundtrip rendering after update' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $h1 = $doc | Select-MarkdownHeadingBlock -Level 1 | Select-Object -First 1
      $h1 | Update-MarkdownHeadingBlock -Text 'Changed' -Document $doc
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should render the updated heading text' {
      $rendered | Should-MatchString '# Changed'
    }

    It 'Should not contain the original title' {
      $rendered | Should-NotMatchString 'Original Title'
    }
  }

  Context 'When using -PassThru' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $heading = $doc | Select-MarkdownHeadingBlock -Level 1 | Select-Object -First 1
      $result = $heading | Update-MarkdownHeadingBlock -Level 2 -Document $doc -PassThru
    }

    It 'Should return the heading block' {
      $result | Should-HaveType ([Markdig.Syntax.HeadingBlock])
    }
  }

  It 'honors -WhatIf' {
    $doc = Import-Markdown -Content $markdown
    $h2 = $doc | Select-MarkdownHeadingBlock -Level 2 | Select-Object -First 1
    $h2 | Update-MarkdownHeadingBlock -Level 5 -Document $doc -WhatIf
    $h2.Level | Should-Be 2
  }
}


Describe 'Set-MarkdownHeadingBlock' -Tags @('unit', 'Heading') {
  BeforeAll {
    $markdown = @"
# Original Title

## Section One

Content.

## Section Two
"@
  }

  Context 'When overwriting level and text' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $h2 = $doc | Select-MarkdownHeadingBlock -Level 2 | Select-Object -First 1
      $h2 | Set-MarkdownHeadingBlock -Level 3 -Text 'Replaced' -Document $doc
    }

    It 'Should change the heading level' {
      $h2.Level | Should-Be 3
    }

    It 'Should update HeaderCharCount' {
      $h2.HeaderCharCount | Should-Be 3
    }

    It 'Should change the heading text' {
      $h2 | ConvertFrom-MarkdownHeadingBlock | Should-Be 'Replaced'
    }
  }

  Context 'Roundtrip rendering after set' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $h1 = $doc | Select-MarkdownHeadingBlock -Level 1 | Select-Object -First 1
      $h1 | Set-MarkdownHeadingBlock -Level 2 -Text 'Changed' -Document $doc
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should render the updated heading level and text' {
      $rendered | Should-MatchString '## Changed'
    }

    It 'Should not contain the original title' {
      $rendered | Should-NotMatchString 'Original Title'
    }
  }

  Context 'When using -PassThru' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $heading = $doc | Select-MarkdownHeadingBlock -Level 1 | Select-Object -First 1
      $result = $heading | Set-MarkdownHeadingBlock -Level 2 -Text 'Test' -Document $doc -PassThru
    }

    It 'Should return the heading block' {
      $result | Should-HaveType ([Markdig.Syntax.HeadingBlock])
    }
  }

  It 'honors -WhatIf' {
    $doc = Import-Markdown -Content $markdown
    $h1 = $doc | Select-MarkdownHeadingBlock -Level 1 | Select-Object -First 1
    $h1 | Set-MarkdownHeadingBlock -Level 2 -Text 'Nope' -Document $doc -WhatIf
    $h1.Level | Should-Be 1
    $h1 | ConvertFrom-MarkdownHeadingBlock | Should-Be 'Original Title'
  }

  It 'requires both -Level and -Text' {
    $doc = Import-Markdown -Content $markdown
    $h1 = $doc | Select-MarkdownHeadingBlock -Level 1 | Select-Object -First 1
    { $h1 | Set-MarkdownHeadingBlock -Level 2 -Document $doc } | Should-Throw
  }
}

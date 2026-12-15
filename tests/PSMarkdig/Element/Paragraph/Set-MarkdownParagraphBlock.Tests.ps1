
Describe 'Set-MarkdownParagraphBlock' -Tags @('unit', 'Paragraph') {
  BeforeAll {
    $markdown = @"
# Title

Original text.

Second paragraph.
"@
  }

  Context 'When overwriting the text' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $paragraph = $doc | Select-MarkdownParagraphBlock | Select-Object -First 1
      $paragraph | Set-MarkdownParagraphBlock -Text 'Replaced.' -Document $doc
    }

    It 'Should change the paragraph text' {
      $paragraph.Inline.FirstChild.Content.ToString() | Should-Be 'Replaced.'
    }
  }

  Context 'Roundtrip rendering after set' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $paragraph = $doc | Select-MarkdownParagraphBlock | Select-Object -First 1
      $paragraph | Set-MarkdownParagraphBlock -Text 'Changed text.' -Document $doc
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should render the updated paragraph text' {
      $rendered | Should-MatchString 'Changed text.'
    }

    It 'Should not contain the original text' {
      $rendered | Should-NotMatchString 'Original text.'
    }
  }

  Context 'When using -PassThru' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $paragraph = $doc | Select-MarkdownParagraphBlock | Select-Object -First 1
      $result = $paragraph | Set-MarkdownParagraphBlock -Text 'Test.' -Document $doc -PassThru
    }

    It 'Should return the paragraph block' {
      $result | Should-HaveType ([Markdig.Syntax.ParagraphBlock])
    }
  }

  It 'honors -WhatIf' {
    $doc = Import-Markdown -Content $markdown
    $paragraph = $doc | Select-MarkdownParagraphBlock | Select-Object -First 1
    $paragraph | Set-MarkdownParagraphBlock -Text 'Nope.' -Document $doc -WhatIf
    $paragraph.Inline.FirstChild.Content.ToString() | Should-Be 'Original text.'
  }

  It 'requires -Text' {
    $doc = Import-Markdown -Content $markdown
    $paragraph = $doc | Select-MarkdownParagraphBlock | Select-Object -First 1
    { $paragraph | Set-MarkdownParagraphBlock -Document $doc } | Should-Throw
  }
}

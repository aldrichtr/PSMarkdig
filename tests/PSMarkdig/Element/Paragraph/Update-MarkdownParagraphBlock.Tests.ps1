
Describe 'Update-MarkdownParagraphBlock' -Tags @('unit', 'Paragraph') {
  BeforeAll {
    $markdown = @"
# Title

Original text.

Second paragraph.
"@
  }

  Context 'When changing the text' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $paragraph = $doc | Select-MarkdownParagraphBlock | Select-Object -First 1
      $paragraph | Update-MarkdownParagraphBlock -Text 'Updated text.' -Document $doc
    }

    It 'Should change the inline text' {
      $paragraph.Inline.FirstChild.Content.ToString() | Should-Be 'Updated text.'
    }
  }

  Context 'When updating leaves other paragraphs untouched' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $paragraphs = @($doc | Select-MarkdownParagraphBlock)
      $first = $paragraphs[0]
      $second = $paragraphs[1]
      $first | Update-MarkdownParagraphBlock -Text 'Changed.' -Document $doc
    }

    It 'Should not change the other paragraph text' {
      $second.Inline.FirstChild.Content.ToString() | Should-Be 'Second paragraph.'
    }
  }

  Context 'Roundtrip rendering after update' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $paragraph = $doc | Select-MarkdownParagraphBlock | Select-Object -First 1
      $paragraph | Update-MarkdownParagraphBlock -Text 'Changed text.' -Document $doc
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
      $result = $paragraph | Update-MarkdownParagraphBlock -Text 'Test.' -Document $doc -PassThru
    }

    It 'Should return the paragraph block' {
      $result | Should-HaveType ([Markdig.Syntax.ParagraphBlock])
    }
  }

  It 'honors -WhatIf' {
    $doc = Import-Markdown -Content $markdown
    $paragraph = $doc | Select-MarkdownParagraphBlock | Select-Object -First 1
    $paragraph | Update-MarkdownParagraphBlock -Text 'Nope.' -Document $doc -WhatIf
    $paragraph.Inline.FirstChild.Content.ToString() | Should-Be 'Original text.'
  }

  Context 'When using the Update-MarkdownParagraph alias' {
    It 'Should behave the same as Update-MarkdownParagraphBlock' {
      $doc = Import-Markdown -Content $markdown
      $paragraph = $doc | Select-MarkdownParagraphBlock | Select-Object -First 1
      $paragraph | Update-MarkdownParagraph -Text 'Via alias.' -Document $doc
      $paragraph.Inline.FirstChild.Content.ToString() | Should-Be 'Via alias.'
    }
  }
}


Describe 'ConvertFrom-MarkdownParagraphBlock' -Tags @('unit', 'Paragraph') {
  BeforeAll {
    $markdown = @"
Plain paragraph text.

[Link Title](https://example.com) with text around it.
"@
    $doc = Import-Markdown -Content $markdown
  }

  Context 'When the paragraph has plain text' {
    BeforeAll {
      $paragraph = $doc | Select-MarkdownParagraphBlock | Select-Object -First 1
    }

    It 'Should return the paragraph text' {
      $paragraph | ConvertFrom-MarkdownParagraphBlock | Should-Be 'Plain paragraph text.'
    }
  }

  Context 'When the paragraph contains a link' {
    BeforeAll {
      $paragraph = $doc | Select-MarkdownParagraphBlock | Select-Object -Last 1
    }

    It 'Should recreate the markdown link syntax by default' {
      $paragraph | ConvertFrom-MarkdownParagraphBlock | Should-Be '[Link Title](https://example.com) with text around it.'
    }

    It 'Should return only the link text with -NoLink' {
      $paragraph | ConvertFrom-MarkdownParagraphBlock -NoLink | Should-Be 'Link Title with text around it.'
    }
  }

  Context 'When converting multiple paragraphs from the pipeline' {
    It 'Should not accumulate text across items' {
      $results = $doc | Select-MarkdownParagraphBlock | ConvertFrom-MarkdownParagraphBlock
      @($results) | Should-BeCollection @(
        'Plain paragraph text.',
        '[Link Title](https://example.com) with text around it.'
      )
    }
  }

  Context 'When using the Format-ParagraphText alias' {
    It 'Should behave the same as ConvertFrom-MarkdownParagraphBlock' {
      $paragraph = $doc | Select-MarkdownParagraphBlock | Select-Object -First 1
      $paragraph | Format-ParagraphText | Should-Be 'Plain paragraph text.'
    }
  }
}

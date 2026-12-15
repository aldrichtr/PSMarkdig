
Describe 'Remove-MarkdownParagraphBlock' -Tags @('unit', 'Paragraph') {
  BeforeAll {
    $markdown = @"
# Title

First paragraph.

Second paragraph.

Third paragraph.
"@
  }

  Context 'When removing a specific paragraph' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $originalCount = $doc.Ast.Count
      $second = $doc | Select-MarkdownParagraphBlock | Select-Object -Index 1
      $second | Remove-MarkdownParagraphBlock -Document $doc
    }

    It 'Should reduce the block count' {
      $doc.Ast.Count | Should-BeLessThan $originalCount
    }

    It 'Should no longer contain the removed paragraph text' {
      $remaining = ($doc | Select-MarkdownParagraphBlock | ForEach-Object { $_.Inline.FirstChild.Content.ToString() }) -join "`n"
      $remaining | Should-NotMatchString 'Second paragraph.'
    }
  }

  Context 'When removing multiple paragraphs' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $doc | Select-MarkdownParagraphBlock | Remove-MarkdownParagraphBlock -Document $doc
    }

    It 'Should remove all paragraphs' {
      $remaining = $doc | Select-MarkdownParagraphBlock
      $remaining | Should-BeNull
    }
  }

  Context 'Roundtrip rendering after remove' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $second = $doc | Select-MarkdownParagraphBlock | Select-Object -Index 1
      $second | Remove-MarkdownParagraphBlock -Document $doc
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should not contain the removed paragraph in output' {
      $rendered | Should-NotMatchString 'Second paragraph.'
    }

    It 'Should still contain the remaining paragraphs' {
      $rendered | Should-MatchString 'First paragraph.'
      $rendered | Should-MatchString 'Third paragraph.'
    }
  }

  Context 'When using the Remove-MarkdownParagraph alias' {
    It 'Should behave the same as Remove-MarkdownParagraphBlock' {
      $doc = Import-Markdown -Content $markdown
      $originalCount = $doc.Ast.Count
      $first = $doc | Select-MarkdownParagraphBlock | Select-Object -First 1
      $first | Remove-MarkdownParagraph -Document $doc
      $doc.Ast.Count | Should-BeLessThan $originalCount
    }
  }
}

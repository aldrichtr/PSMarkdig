
Describe 'Select-MarkdownParagraphBlock' -Tags @('unit', 'Paragraph') {
  BeforeAll {
    $markdown = @"
---
title: Test
---

# Title

First paragraph.

Second paragraph with more text.

## Section

Third paragraph.
"@
    $doc = Import-Markdown -Content $markdown
  }

  Context 'When getting all paragraphs' {
    BeforeAll {
      $paragraphs = $doc | Select-MarkdownParagraphBlock
    }

    It 'Should return all paragraph blocks' {
      @($paragraphs).Count | Should-Be 3
    }

    It 'Should return ParagraphBlock types' {
      $paragraphs | Should-All { $_ -is [Markdig.Syntax.ParagraphBlock] }
    }
  }

  Context 'When document has no paragraphs' {
    BeforeAll {
      $noParagraphDoc = Import-Markdown -Content '# Just a heading'
    }

    It 'Should return nothing' {
      $result = $noParagraphDoc | Select-MarkdownParagraphBlock
      $result | Should-BeNull
    }
  }

  Context 'When passed as positional argument' {
    It 'Should accept a MarkdigDocument' {
      $paragraphs = Select-MarkdownParagraphBlock $doc
      @($paragraphs).Count | Should-Be 3
    }
  }

  Context 'When using the Select-MarkdownParagraph alias' {
    It 'Should behave the same as Select-MarkdownParagraphBlock' {
      $paragraphs = $doc | Select-MarkdownParagraph
      @($paragraphs).Count | Should-Be 3
    }
  }
}

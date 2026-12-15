
Describe 'Add-MarkdownParagraphBlock' -Tags @('unit', 'Paragraph') {
  BeforeAll {
    $markdown = @"
# Existing Title

Some content here.
"@
  }

  Context 'When appending a paragraph at the end' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $originalCount = $doc.Ast.Count
      $doc | Add-MarkdownParagraphBlock -Text 'New paragraph.'
    }

    It 'Should add a block to the document' {
      $doc.Ast.Count | Should-Be ($originalCount + 1)
    }

    It 'Should add a ParagraphBlock as the last element' {
      $last = $doc.Ast[$doc.Ast.Count - 1]
      $last | Should-HaveType ([Markdig.Syntax.ParagraphBlock])
    }

    It 'Should set the paragraph text' {
      $last = $doc.Ast[$doc.Ast.Count - 1]
      $last.Inline.FirstChild.Content.ToString() | Should-Be 'New paragraph.'
    }
  }

  Context 'When inserting at a specific position' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $doc | Add-MarkdownParagraphBlock -Text 'Inserted.' -Position 0
    }

    It 'Should insert at position 0' {
      $first = $doc.Ast[0]
      $first | Should-HaveType ([Markdig.Syntax.ParagraphBlock])
      $first.Inline.FirstChild.Content.ToString() | Should-Be 'Inserted.'
    }
  }

  Context 'Roundtrip rendering after add' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $doc | Add-MarkdownParagraphBlock -Text 'Appended paragraph.'
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should contain the new paragraph in rendered output' {
      $rendered | Should-MatchString 'Appended paragraph.'
    }

    It 'Should still contain the original content' {
      $rendered | Should-MatchString '# Existing Title'
      $rendered | Should-MatchString 'Some content here.'
    }
  }

  Context 'When using -PassThru' {
    It 'Should return the document' {
      $doc = Import-Markdown -Content $markdown
      $result = $doc | Add-MarkdownParagraphBlock -Text 'Test.' -PassThru
      Should-HaveType -Actual $result -Expected ([MarkdigDocument])
    }
  }

  It 'honors -WhatIf' {
    $doc = Import-Markdown -Content $markdown
    $originalCount = $doc.Ast.Count
    $doc | Add-MarkdownParagraphBlock -Text 'Nope.' -WhatIf
    $doc.Ast.Count | Should-Be $originalCount
  }

  Context 'When using the Add-MarkdownParagraph alias' {
    It 'Should behave the same as Add-MarkdownParagraphBlock' {
      $doc = Import-Markdown -Content $markdown
      $originalCount = $doc.Ast.Count
      $doc | Add-MarkdownParagraph -Text 'Via alias.'
      $doc.Ast.Count | Should-Be ($originalCount + 1)
    }
  }
}

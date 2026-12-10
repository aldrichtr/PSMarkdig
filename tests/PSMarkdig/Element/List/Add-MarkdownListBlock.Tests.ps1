
Describe 'Add-MarkdownListBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = @"
# Existing Title

Some content here.
"@
  }

  Context 'When appending an unordered list at the end' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $originalCount = $doc.Ast.Count
      $doc | Add-MarkdownListBlock -Items 'First', 'Second', 'Third'
    }

    It 'Should add a block to the document' {
      $doc.Ast.Count | Should-Be ($originalCount + 1)
    }

    It 'Should add a ListBlock as the last element' {
      $last = $doc.Ast[$doc.Ast.Count - 1]
      Should-HaveType -Actual $last -Expected ([Markdig.Syntax.ListBlock])
    }

    It 'Should be unordered' {
      $last = $doc.Ast[$doc.Ast.Count - 1]
      $last.IsOrdered | Should-BeFalse
    }

    It 'Should have 3 list items' {
      $last = $doc.Ast[$doc.Ast.Count - 1]
      $last.Count | Should-Be 3
    }
  }

  Context 'When appending an ordered list' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $doc | Add-MarkdownListBlock -Items 'Alpha', 'Beta' -Ordered -StartNumber 3
    }

    It 'Should be ordered' {
      $last = $doc.Ast[$doc.Ast.Count - 1]
      $last.IsOrdered | Should-BeTrue
    }

    It 'Should start numbering at the given start number' {
      $last = $doc.Ast[$doc.Ast.Count - 1]
      $last.OrderedStart | Should-Be '3'
    }
  }

  Context 'When inserting at a specific position' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $doc | Add-MarkdownListBlock -Items 'Inserted' -Position 0
    }

    It 'Should insert at position 0' {
      $first = $doc.Ast[0]
      Should-HaveType -Actual $first -Expected ([Markdig.Syntax.ListBlock])
    }
  }

  Context 'Roundtrip rendering after add' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $doc | Add-MarkdownListBlock -Items 'Appended item'
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should contain the new list item in rendered output' {
      $rendered | Should-MatchString 'Appended item'
    }

    It 'Should still contain the original heading' {
      $rendered | Should-MatchString '# Existing Title'
    }
  }

  Context 'When using -PassThru' {
    It 'Should return the document' {
      $doc = Import-Markdown -Content $markdown
      $result = $doc | Add-MarkdownListBlock -Items 'Test' -PassThru
      Should-HaveType -Actual $result -Expected ([MarkdigDocument])
    }
  }

  It 'honors -WhatIf' {
    $doc = Import-Markdown -Content $markdown
    $originalCount = $doc.Ast.Count
    $doc | Add-MarkdownListBlock -Items 'Nope' -WhatIf
    $doc.Ast.Count | Should-Be $originalCount
  }
}

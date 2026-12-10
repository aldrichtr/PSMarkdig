
Describe 'Remove-MarkdownListBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = @"
# Title

- Item one
- Item two

Some text.

1. First
2. Second

### Subsection
"@
  }

  Context 'When removing a specific list' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $originalCount = $doc.Ast.Count
      $lists = $doc | Select-MarkdownListBlock
      $unorderedList = $lists[0]
      Remove-MarkdownListBlock -List $unorderedList
    }

    It 'Should reduce the block count' {
      $doc.Ast.Count | Should-BeLessThan $originalCount
    }

    It 'Should no longer contain the unordered list' {
      $remaining = $doc | Select-MarkdownListBlock
      $remaining.Element.IsOrdered | Should-BeTrue
    }
  }

  Context 'When removing multiple lists' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      # Unbroken pipeline chain: Select-MarkdownListBlock's output flows directly
      # into Remove-MarkdownListBlock without being captured into a variable first,
      # so no unroll happens at the pipe.
      $doc | Select-MarkdownListBlock | Remove-MarkdownListBlock
    }

    It 'Should remove all lists' {
      $remaining = $doc | Select-MarkdownListBlock
      $remaining | Should-BeNull
    }

    It 'Should still have the headings' {
      $headings = $doc | Select-MarkdownHeadingBlock
      @($headings).Count | Should-Be 2
    }
  }

  Context 'Roundtrip rendering after remove' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $lists = $doc | Select-MarkdownListBlock
      $orderedList = $lists[1]
      Remove-MarkdownListBlock -List $orderedList
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should not contain the removed list in output' {
      $rendered | Should-NotMatchString 'First'
      $rendered | Should-NotMatchString 'Second'
    }

    It 'Should still contain the remaining list' {
      $rendered | Should-MatchString 'Item one'
    }
  }

  It 'honors -WhatIf' {
    $doc = Import-Markdown -Content $markdown
    $originalCount = $doc.Ast.Count
    $doc | Select-MarkdownListBlock | Remove-MarkdownListBlock -WhatIf
    $doc.Ast.Count | Should-Be $originalCount
  }
}

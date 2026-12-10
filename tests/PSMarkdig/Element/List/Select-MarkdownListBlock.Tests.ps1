Describe 'Select-MarkdownListBlock' -Tags @('unit') {
  BeforeAll {
    $markdownWithList = @"
# Heading

- Item one
- Item two
- Item three

Some trailing text.
"@
    $markdownWithoutList = @"
# No List

Just a regular document.
"@
    $markdownWithTwoLists = @"
- A
- B

1. C
2. D
"@
    $docWithList = Import-Markdown -Content $markdownWithList
    $docWithoutList = Import-Markdown -Content $markdownWithoutList
    $docWithTwoLists = Import-Markdown -Content $markdownWithTwoLists
  }

  Context 'Select returns a MarkdigElement wrapper (ADR-0015)' {
    It 'Should return a MarkdigElement when piped a MarkdigDocument' {
      $wrapped = $docWithList | Select-MarkdownListBlock
      $wrapped | Should-NotBeNull
      Should-HaveType -Actual $wrapped -Expected ([MarkdigElement])
    }

    It 'Should wrap a Markdig.Syntax.ListBlock (not unrolled ListItemBlock children)' {
      $wrapped = $docWithList | Select-MarkdownListBlock
      Should-HaveType -Actual $wrapped.Element -Expected ([Markdig.Syntax.ListBlock])
    }

    It 'Should return a MarkdigElement when passed as argument' {
      $wrapped = Select-MarkdownListBlock $docWithList
      $wrapped | Should-NotBeNull
      Should-HaveType -Actual $wrapped -Expected ([MarkdigElement])
    }

    It 'Should reflect the list items via the wrapped ListBlock (IsOrdered/Count)' {
      $wrapped = $docWithList | Select-MarkdownListBlock
      $wrapped.Element.IsOrdered | Should-BeFalse
      $wrapped.Element.Count | Should-Be 3
    }

    It 'Should carry the owning MarkdigDocument' {
      $wrapped = $docWithList | Select-MarkdownListBlock
      [object]::ReferenceEquals($wrapped.Document, $docWithList) | Should-BeTrue
    }
  }

  Context 'When document has no list' {
    It 'Should return null' {
      $list = $docWithoutList | Select-MarkdownListBlock
      $list | Should-BeNull
    }
  }

  Context 'When document has multiple lists' {
    It 'Should return each ListBlock as a separate MarkdigElement, not a combined/unrolled array of items' {
      $lists = $docWithTwoLists | Select-MarkdownListBlock
      @($lists).Count | Should-Be 2
      $lists | Should-All { $_ -is [MarkdigElement] -and $_.Element -is [Markdig.Syntax.ListBlock] }
    }
  }

  Context 'Backward compatibility with raw MarkdownDocument' {
    It 'Should accept a raw MarkdownDocument as argument' {
      $wrapped = Select-MarkdownListBlock $docWithList.Ast
      $wrapped | Should-NotBeNull
      Should-HaveType -Actual $wrapped -Expected ([MarkdigElement])
      Should-HaveType -Actual $wrapped.Element -Expected ([Markdig.Syntax.ListBlock])
    }
  }
}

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

  Context 'Select returns a raw Markdig object' {
    It 'Should return a list block when piped a MarkdigDocument' {
      $list = $docWithList | Select-MarkdownListBlock
      $list | Should-NotBeNull
    }

    It 'Should return a Markdig.Syntax.ListBlock (not unrolled ListItemBlock children)' {
      $list = $docWithList | Select-MarkdownListBlock
      Should-HaveType -Actual $list -Expected ([Markdig.Syntax.ListBlock])
    }

    It 'Should return a list block when passed as argument' {
      $list = Select-MarkdownListBlock $docWithList
      $list | Should-NotBeNull
    }

    It 'Should reflect the list items via the ListBlock container (IsOrdered/Count)' {
      $list = $docWithList | Select-MarkdownListBlock
      $list.IsOrdered | Should-BeFalse
      $list.Count | Should-Be 3
    }
  }

  Context 'When document has no list' {
    It 'Should return null' {
      $list = $docWithoutList | Select-MarkdownListBlock
      $list | Should-BeNull
    }
  }

  Context 'When document has multiple lists' {
    It 'Should return each ListBlock as a separate object, not a combined/unrolled array of items' {
      $lists = $docWithTwoLists | Select-MarkdownListBlock
      @($lists).Count | Should-Be 2
      $lists | Should-All { $_ -is [Markdig.Syntax.ListBlock] }
    }
  }

  Context 'Backward compatibility with raw MarkdownDocument' {
    It 'Should accept a raw MarkdownDocument as argument' {
      $list = Select-MarkdownListBlock $docWithList.Ast
      $list | Should-NotBeNull
      Should-HaveType -Actual $list -Expected ([Markdig.Syntax.ListBlock])
    }
  }
}

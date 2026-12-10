
Describe 'Select-MarkdownListItemBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = @"
- Item One
- Item Two
  - Nested Item

1. Ordered One
2. Ordered Two

- [ ] Task unchecked
- [x] Task checked
- Plain item
"@
    $doc = Import-Markdown -Content $markdown
  }

  Context 'When getting all list items' {
    It 'Should return all items wrapped as MarkdigElement' {
      $items = $doc | Select-MarkdownListItemBlock
      @($items).Count | Should-Be 8
      $items | Should-All { $_ -is [MarkdigElement] -and $_.Element -is [Markdig.Syntax.ListItemBlock] }
    }
  }

  Context 'When scoped to a single ListBlock' {
    It 'Should return only items from that list' {
      # Select-MarkdownListBlock now returns a MarkdigElement per list, which is never
      # itself enumerable, so piping through Select-Object -First 1 is safe (see ADR-0015).
      $list = $doc | Select-MarkdownListBlock | Select-Object -First 1
      $items = Select-MarkdownListItemBlock -Element $list
      @($items).Count | Should-Be 3
    }
  }

  Context 'When filtering task-list items' {
    It 'Should return only items with a checkbox' {
      $items = $doc | Select-MarkdownListItemBlock -TaskList
      @($items).Count | Should-Be 2
    }

    It 'Should return only checked items for -Checked' {
      $items = $doc | Select-MarkdownListItemBlock -Checked
      @($items).Count | Should-Be 1
    }

    It 'Should return only unchecked items for -Unchecked' {
      $items = $doc | Select-MarkdownListItemBlock -Unchecked
      @($items).Count | Should-Be 1
    }
  }

  Context 'When document has no lists' {
    It 'Should return nothing' {
      $noListDoc = Import-Markdown -Content "Just a paragraph."
      $result = $noListDoc | Select-MarkdownListItemBlock
      $result | Should-BeNull
    }
  }

  Context 'When using the Select-MarkdownListItem alias' {
    It 'Should behave the same as Select-MarkdownListItemBlock' {
      $items = $doc | Select-MarkdownListItem
      @($items).Count | Should-Be 8
    }
  }

  Context 'When selecting a single ListItemBlock' {
    # MarkdigElement is never itself enumerable, so a single match is never unrolled -
    # no need for @(...) guards here (see ADR-0015).
    It 'Should return exactly one MarkdigElement when piped' {
      $item = $doc | Select-MarkdownListItemBlock -Checked
      Should-HaveType -Actual $item -Expected ([MarkdigElement])
      Should-HaveType -Actual $item.Element -Expected ([Markdig.Syntax.ListItemBlock])
    }

    It 'Should return exactly one MarkdigElement on direct assignment' {
      $item = Select-MarkdownListItemBlock -Element $doc -Checked
      Should-HaveType -Actual $item -Expected ([MarkdigElement])
      Should-HaveType -Actual $item.Element -Expected ([Markdig.Syntax.ListItemBlock])
    }
  }
}

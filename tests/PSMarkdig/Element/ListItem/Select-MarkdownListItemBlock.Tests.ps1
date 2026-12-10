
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
    It 'Should return all ListItemBlock types' {
      $items = $doc | Select-MarkdownListItemBlock
      @($items).Count | Should-Be 8
      $items | Should-All { $_ -is [Markdig.Syntax.ListItemBlock] }
    }
  }

  Context 'When scoped to a single ListBlock' {
    It 'Should return only items from that list' {
      # Pass the already-selected ListBlock via -Element, not piped: piping a scalar
      # enumerable Markdig value (ListBlock implements IList<Block>) held in a variable
      # always re-unrolls it into its own ListItemBlock children - standard PowerShell pipe
      # semantics on the caller's variable, not fixable on the receiving side. See
      # ADR-0014's "Consequences" section.
      $list = $doc | Select-MarkdigDescendant -Type 'Markdig.Syntax.ListBlock' | Select-Object -First 1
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
    # ListItemBlock is a ContainerBlock (IList<Block>/IEnumerable); PowerShell's pipeline can
    # unroll a lone match into its own children instead of returning the item itself. Guard
    # against that regression for both piped and direct-assignment callers.
    It 'Should return exactly one ListItemBlock when piped' {
      $item = $doc | Select-MarkdownListItemBlock -Checked
      @($item).Count | Should-Be 1
      Should-HaveType -Actual $item -Expected ([Markdig.Syntax.ListItemBlock])
    }

    It 'Should return exactly one ListItemBlock on direct assignment' {
      $item = Select-MarkdownListItemBlock -Element $doc -Checked
      @($item).Count | Should-Be 1
      Should-HaveType -Actual $item -Expected ([Markdig.Syntax.ListItemBlock])
    }
  }
}

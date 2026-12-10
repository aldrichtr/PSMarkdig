
Describe 'Remove-MarkdownListItemBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = @"
- Item One
- Item Two
- Item Three

1. Ordered One
2. Ordered Two

- [ ] Task unchecked
- [x] Task checked
"@
  }

  Context 'When removing a specific list item' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      # ListItemBlock is a ContainerBlock/IEnumerable: storing a scalar match in a
      # variable and then piping *that variable* (`$item | ...`) always re-enumerates
      # it, the same as piping any other IEnumerable - this is standard PowerShell
      # pipeline behavior, not specific to Markdig. Chaining the selector directly into
      # Remove- (no intermediate variable) avoids a second pipe stage on an already
      # captured scalar; binding via the -ListItem parameter is equally safe.
      $doc | Select-MarkdownListItemBlock -Checked | Remove-MarkdownListItemBlock -Document $doc -Confirm:$false
    }

    It 'Should no longer contain any checked task-list items' {
      $remaining = $doc | Select-MarkdownListItemBlock -Checked
      $remaining | Should-BeNull
    }

    It 'Should still contain the unchecked task-list item' {
      $remaining = $doc | Select-MarkdownListItemBlock -Unchecked
      Should-HaveType -Actual $remaining -Expected ([Markdig.Syntax.ListItemBlock])
    }
  }

  Context 'When removing multiple items via the pipeline' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $doc | Select-MarkdownListItemBlock -TaskList | Remove-MarkdownListItemBlock -Document $doc -Confirm:$false
    }

    It 'Should remove all task-list items' {
      $remaining = $doc | Select-MarkdownListItemBlock -TaskList
      $remaining | Should-BeNull
    }
  }

  Context 'Roundtrip rendering after remove' {
    It 'Should render the remaining items correctly after removing the middle one' {
      $doc = Import-Markdown -Content "- Item One`n- Item Two`n- Item Three"
      $items = $doc | Select-MarkdownListItemBlock
      $middle = $null
      $count = 0
      foreach ($i in $items) {
        $count++
        if ($count -eq 2) { $middle = $i }
      }
      Remove-MarkdownListItemBlock -ListItem $middle -Document $doc -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString "- Item One`n- Item Three"
    }

    It 'Should render correctly after removing the last item' {
      $doc = Import-Markdown -Content "- Item One`n- Item Two`n- Item Three"
      $items = $doc | Select-MarkdownListItemBlock
      $last = $null
      foreach ($i in $items) { $last = $i }
      Remove-MarkdownListItemBlock -ListItem $last -Document $doc -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString "- Item One`n- Item Two"
    }
  }

  Context 'When using the Remove-MarkdownListItem alias' {
    It 'Should behave the same as Remove-MarkdownListItemBlock' {
      $doc = Import-Markdown -Content $markdown
      $doc | Select-MarkdownListItemBlock -Checked | Remove-MarkdownListItem -Document $doc -Confirm:$false

      $remaining = $doc | Select-MarkdownListItemBlock -Checked
      $remaining | Should-BeNull
    }
  }

  Context 'When -WhatIf is specified' {
    It 'Should not remove the item' {
      $doc = Import-Markdown -Content $markdown
      $doc | Select-MarkdownListItemBlock -Checked | Remove-MarkdownListItemBlock -Document $doc -WhatIf

      $remaining = $doc | Select-MarkdownListItemBlock -Checked
      Should-HaveType -Actual $remaining -Expected ([Markdig.Syntax.ListItemBlock])
    }
  }
}

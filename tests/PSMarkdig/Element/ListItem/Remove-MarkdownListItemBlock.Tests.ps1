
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
      $doc | Select-MarkdownListItemBlock -Checked | Remove-MarkdownListItemBlock -Document $doc -Confirm:$false
    }

    It 'Should no longer contain any checked task-list items' {
      $remaining = $doc | Select-MarkdownListItemBlock -Checked
      $remaining | Should-BeNull
    }

    It 'Should still contain the unchecked task-list item' {
      $remaining = $doc | Select-MarkdownListItemBlock -Unchecked
      Should-HaveType -Actual $remaining -Expected ([MarkdigElement])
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
      $middle = $items[1]
      Remove-MarkdownListItemBlock -ListItem $middle -Document $doc -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString "- Item One`n- Item Three"
    }

    It 'Should render correctly after removing the last item' {
      $doc = Import-Markdown -Content "- Item One`n- Item Two`n- Item Three"
      $items = $doc | Select-MarkdownListItemBlock
      $last = $items[2]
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
      Should-HaveType -Actual $remaining -Expected ([MarkdigElement])
    }
  }
}

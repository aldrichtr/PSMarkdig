
Describe 'Remove-MarkdownTaskList' -Tags @('unit') {
  BeforeAll {
    $markdown = @"
- Item One
- Item Two
- Item Three

- [ ] Task unchecked
- [x] Task checked
"@
  }

  Context 'When removing a specific task-list item' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $doc | Select-MarkdownTaskList -Checked | Remove-MarkdownTaskList -Document $doc -Confirm:$false
    }

    It 'Should no longer contain any checked task-list items' {
      $remaining = $doc | Select-MarkdownTaskList -Checked
      $remaining | Should-BeNull
    }

    It 'Should still contain the unchecked task-list item' {
      $remaining = $doc | Select-MarkdownTaskList -Unchecked
      Should-HaveType -Actual $remaining -Expected ([MarkdigElement])
    }

    It 'Should not have removed any plain list items' {
      $plain = $doc | Select-MarkdownListItemBlock | Where-Object {
        $null -eq (Get-MarkdigListItemTask -ListItem $_.Element)
      }
      @($plain).Count | Should-Be 3
    }
  }

  Context 'When removing all task-list items via the pipeline' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $doc | Select-MarkdownTaskList | Remove-MarkdownTaskList -Document $doc -Confirm:$false
    }

    It 'Should remove all task-list items' {
      $remaining = $doc | Select-MarkdownTaskList
      $remaining | Should-BeNull
    }
  }

  Context 'When the given item has no checkbox' {
    It 'Should warn but still remove the item' {
      $doc = Import-Markdown -Content $markdown
      $item = $doc | Select-MarkdownListItemBlock | Select-Object -First 1
      Remove-MarkdownTaskList -TaskItem $item -Document $doc -Confirm:$false -WarningVariable warnings -WarningAction SilentlyContinue

      @($warnings).Count | Should-Be 1
      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-NotMatchString 'Item One'
    }
  }

  Context 'When -WhatIf is specified' {
    It 'Should not remove the item' {
      $doc = Import-Markdown -Content $markdown
      $doc | Select-MarkdownTaskList -Checked | Remove-MarkdownTaskList -Document $doc -WhatIf

      $remaining = $doc | Select-MarkdownTaskList -Checked
      Should-HaveType -Actual $remaining -Expected ([MarkdigElement])
    }
  }
}

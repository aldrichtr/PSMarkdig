
Describe 'Update-MarkdownTaskList' -Tags @('unit') {
  BeforeAll {
    $markdown = @"
- Item One

- [ ] Task unchecked
- [x] Task checked
"@
  }

  Context 'When updating text on a task-list item' {
    It 'Should preserve the checkbox and Checked state' {
      $doc = Import-Markdown -Content $markdown
      $item = $doc | Select-MarkdownTaskList -Checked
      Update-MarkdownTaskList -TaskItem $item -Document $doc -Text 'Updated checked text' -Confirm:$false

      $stillChecked = $doc | Select-MarkdownTaskList -Checked
      Should-HaveType -Actual $stillChecked -Expected ([MarkdigElement])
    }
  }

  Context 'When setting -Checked on an unchecked task item' {
    It 'Should flip the Checked state to true' {
      $doc = Import-Markdown -Content $markdown
      $item = $doc | Select-MarkdownTaskList -Unchecked
      Update-MarkdownTaskList -TaskItem $item -Document $doc -Checked -Confirm:$false

      $nowUnchecked = $doc | Select-MarkdownTaskList -Unchecked
      $nowUnchecked | Should-BeNull
    }
  }

  Context 'When setting -Unchecked on a checked task item' {
    It 'Should flip the Checked state to false' {
      $doc = Import-Markdown -Content $markdown
      $item = $doc | Select-MarkdownTaskList -Checked
      Update-MarkdownTaskList -TaskItem $item -Document $doc -Unchecked -Confirm:$false

      $nowChecked = $doc | Select-MarkdownTaskList -Checked
      $nowChecked | Should-BeNull
    }
  }

  Context 'When using -PassThru' {
    It 'Should return the updated MarkdigElement' {
      $doc = Import-Markdown -Content '- [ ] Buy milk'
      $item = $doc | Select-MarkdownTaskList
      $result = Update-MarkdownTaskList -TaskItem $item -Document $doc -Text 'Buy oat milk' -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Syntax.ListItemBlock])
    }

    It 'Should not return anything without -PassThru' {
      $doc = Import-Markdown -Content '- [ ] Buy milk'
      $item = $doc | Select-MarkdownTaskList
      $result = Update-MarkdownTaskList -TaskItem $item -Document $doc -Text 'Buy oat milk' -Confirm:$false

      $result | Should-BeNull
    }
  }

  Context 'Hiding the ListItemBlock plumbing' {
    It 'Should behave identically to Update-MarkdownListItemBlock on the equivalent item' {
      $docA = Import-Markdown -Content '- [ ] Buy milk'
      $itemA = $docA | Select-MarkdownTaskList
      Update-MarkdownTaskList -TaskItem $itemA -Document $docA -Text 'Buy milk' -Checked -Confirm:$false

      $docB = Import-Markdown -Content '- [ ] Buy milk'
      $itemB = $docB | Select-MarkdownListItemBlock -TaskList
      Update-MarkdownListItemBlock -ListItem $itemB -Document $docB -Text 'Buy milk' -Checked -Confirm:$false

      $textA = ConvertFrom-MarkdownListItemBlock -ListItem ($docA | Select-MarkdownListItemBlock)
      $textB = ConvertFrom-MarkdownListItemBlock -ListItem ($docB | Select-MarkdownListItemBlock)
      $textA | Should-BeString $textB
    }
  }

  Context 'When -WhatIf is specified' {
    It 'Should not modify the item' {
      $doc = Import-Markdown -Content '- [ ] Buy milk'
      $item = $doc | Select-MarkdownTaskList
      Update-MarkdownTaskList -TaskItem $item -Document $doc -Text 'Buy oat milk' -WhatIf

      $rendered = ConvertFrom-MarkdownListItemBlock -ListItem ($doc | Select-MarkdownListItemBlock)
      $rendered | Should-MatchString 'Buy milk'
    }
  }
}

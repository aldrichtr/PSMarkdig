
Describe 'Set-MarkdownTaskList' -Tags @('unit') {
  Context 'When overwriting a task-list item text' {
    It 'Should replace the text and keep the checkbox' {
      $doc = Import-Markdown -Content '- [ ] Buy milk'
      $item = $doc | Select-MarkdownTaskList
      Set-MarkdownTaskList -TaskItem $item -Document $doc -Text 'Buy oat milk' -Confirm:$false

      $task = $doc | Select-MarkdownTaskList
      Should-HaveType -Actual $task -Expected ([MarkdigElement])
      $text = ConvertFrom-MarkdownListItemBlock -ListItem $task
      $text | Should-MatchString 'Buy oat milk'
    }
  }

  Context 'When Checked is omitted' {
    It 'Should default to unchecked' {
      $doc = Import-Markdown -Content '- [x] Buy milk'
      $item = $doc | Select-MarkdownTaskList
      Set-MarkdownTaskList -TaskItem $item -Document $doc -Text 'Buy oat milk' -Confirm:$false

      $checked = $doc | Select-MarkdownTaskList -Checked
      $checked | Should-BeNull
      $unchecked = $doc | Select-MarkdownTaskList -Unchecked
      Should-HaveType -Actual $unchecked -Expected ([MarkdigElement])
    }
  }

  Context 'When -Checked is specified' {
    It 'Should mark the item checked' {
      $doc = Import-Markdown -Content '- [ ] Buy milk'
      $item = $doc | Select-MarkdownTaskList
      Set-MarkdownTaskList -TaskItem $item -Document $doc -Text 'Buy oat milk' -Checked -Confirm:$false

      $checked = $doc | Select-MarkdownTaskList -Checked
      Should-HaveType -Actual $checked -Expected ([MarkdigElement])
    }
  }

  Context 'Always keeping the item as a task-list item' {
    It 'Should still have a checkbox even though -TaskList is never specified by the caller' {
      $doc = Import-Markdown -Content '- [x] Buy milk'
      $item = $doc | Select-MarkdownTaskList
      Set-MarkdownTaskList -TaskItem $item -Document $doc -Text 'Buy oat milk' -Confirm:$false

      $task = $doc | Select-MarkdownListItemBlock -TaskList
      Should-HaveType -Actual $task -Expected ([MarkdigElement])
    }
  }

  Context 'When using -PassThru' {
    It 'Should return the overwritten MarkdigElement' {
      $doc = Import-Markdown -Content '- [ ] Buy milk'
      $item = $doc | Select-MarkdownTaskList
      $result = Set-MarkdownTaskList -TaskItem $item -Document $doc -Text 'Changed' -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Syntax.ListItemBlock])
    }

    It 'Should not return anything without -PassThru' {
      $doc = Import-Markdown -Content '- [ ] Buy milk'
      $item = $doc | Select-MarkdownTaskList
      $result = Set-MarkdownTaskList -TaskItem $item -Document $doc -Text 'Changed' -Confirm:$false

      $result | Should-BeNull
    }
  }

  Context 'When -WhatIf is specified' {
    It 'Should not modify the item' {
      $doc = Import-Markdown -Content '- [ ] Buy milk'
      $item = $doc | Select-MarkdownTaskList
      Set-MarkdownTaskList -TaskItem $item -Document $doc -Text 'Changed' -WhatIf

      $text = ConvertFrom-MarkdownListItemBlock -ListItem ($doc | Select-MarkdownTaskList)
      $text | Should-MatchString 'Buy milk'
    }
  }
}

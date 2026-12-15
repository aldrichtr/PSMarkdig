
Describe 'ConvertTo-MarkdownTaskList' -Tags @('unit') {
  Context 'When converting plain text' {
    It 'Should return a detached MarkdigElement wrapping a task-list ListItemBlock' {
      $item = ConvertTo-MarkdownTaskList -Text 'Buy milk'
      Should-HaveType -Actual $item -Expected ([MarkdigElement])
      Should-HaveType -Actual $item.Element -Expected ([Markdig.Syntax.ListItemBlock])
      $item.Element.Parent | Should-BeNull

      $task = Get-MarkdigListItemTask -ListItem $item.Element
      $task | Should-NotBeNull
    }

    It 'Should have a $null Document (ADR-0015)' {
      $item = ConvertTo-MarkdownTaskList -Text 'Buy milk'
      $item.Document | Should-BeNull
    }

    It 'Should default to unchecked' {
      $item = ConvertTo-MarkdownTaskList -Text 'Buy milk'
      $task = Get-MarkdigListItemTask -ListItem $item.Element
      $task.Checked | Should-BeFalse
    }
  }

  Context 'When -Checked is specified' {
    It 'Should set the Checked state to true' {
      $item = ConvertTo-MarkdownTaskList -Text 'Buy milk' -Checked
      $task = Get-MarkdigListItemTask -ListItem $item.Element
      $task.Checked | Should-BeTrue
    }
  }

  Context 'Hiding the ListItemBlock plumbing' {
    It 'Should always have a checkbox, without the caller specifying -TaskList' {
      $viaTaskList = ConvertTo-MarkdownTaskList -Text 'Buy milk' -Checked
      $viaListItemBlock = ConvertTo-MarkdownListItemBlock -Text 'Buy milk' -TaskList -Checked

      $taskA = Get-MarkdigListItemTask -ListItem $viaTaskList.Element
      $taskB = Get-MarkdigListItemTask -ListItem $viaListItemBlock.Element
      $taskA.Checked | Should-Be $taskB.Checked
    }
  }

  Context 'When adding the converted item to a real list' {
    It 'Should render correctly once attached via Add-MarkdownListItemBlock' {
      $doc = Import-Markdown -Content '- Item One'
      $list = $doc | Select-MarkdownListBlock

      $newItem = ConvertTo-MarkdownTaskList -Text 'Buy milk'
      $newItemText = (ConvertFrom-MarkdownTaskList -TaskItem $newItem).Text
      Add-MarkdownTaskList -List $list -Text $newItemText -Confirm:$false

      $task = $doc | Select-MarkdownTaskList
      Should-HaveType -Actual $task -Expected ([MarkdigElement])
    }
  }

  Context 'When piping text in' {
    It 'Should accept text from the pipeline' {
      $item = 'Buy milk' | ConvertTo-MarkdownTaskList
      $result = ConvertFrom-MarkdownTaskList -TaskItem $item
      $result.Text | Should-Be 'Buy milk'
    }
  }
}

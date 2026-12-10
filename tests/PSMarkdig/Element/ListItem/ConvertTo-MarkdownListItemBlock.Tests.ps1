
Describe 'ConvertTo-MarkdownListItemBlock' -Tags @('unit') {
  Context 'When converting plain text' {
    It 'Should return a detached ListItemBlock' {
      $item = ConvertTo-MarkdownListItemBlock -Text 'New Item'
      Should-HaveType -Actual $item -Expected ([Markdig.Syntax.ListItemBlock])
      $item.Parent | Should-BeNull
    }

    It 'Should contain the given text' {
      $item = ConvertTo-MarkdownListItemBlock -Text 'New Item'
      $text = ConvertFrom-MarkdownListItemBlock -ListItem $item
      $text.Trim() | Should-Be 'New Item'
    }
  }

  Context 'When converting task-list text' {
    It 'Should set the Checked state for -Checked' {
      $item = ConvertTo-MarkdownListItemBlock -Text 'Buy milk' -TaskList -Checked
      $task = Get-MarkdigListItemTask -ListItem $item
      $task.Checked | Should-BeTrue
    }

    It 'Should default to unchecked for plain -TaskList' {
      $item = ConvertTo-MarkdownListItemBlock -Text 'Buy milk' -TaskList
      $task = Get-MarkdigListItemTask -ListItem $item
      $task.Checked | Should-BeFalse
    }
  }

  Context 'When adding the converted item to a real list' {
    It 'Should render correctly once attached via Add-MarkdownListItemBlock' {
      $doc = Import-Markdown -Content '- Item One'
      $item = $doc | Select-MarkdownListItemBlock
      $list = $item.Parent

      $newItemText = ConvertFrom-MarkdownListItemBlock -ListItem (ConvertTo-MarkdownListItemBlock -Text 'Item Two')
      Add-MarkdownListItemBlock -List $list -Text $newItemText.Trim() -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString "- Item One`n- Item Two"
    }
  }

  Context 'When piping text in' {
    It 'Should accept text from the pipeline' {
      $item = 'Piped Item' | ConvertTo-MarkdownListItemBlock
      $text = ConvertFrom-MarkdownListItemBlock -ListItem $item
      $text.Trim() | Should-Be 'Piped Item'
    }
  }
}

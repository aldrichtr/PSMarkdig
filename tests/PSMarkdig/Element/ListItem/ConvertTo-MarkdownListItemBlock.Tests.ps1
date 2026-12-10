
Describe 'ConvertTo-MarkdownListItemBlock' -Tags @('unit') {
  Context 'When converting plain text' {
    It 'Should return a detached MarkdigElement wrapping a ListItemBlock' {
      $item = ConvertTo-MarkdownListItemBlock -Text 'New Item'
      Should-HaveType -Actual $item -Expected ([MarkdigElement])
      Should-HaveType -Actual $item.Element -Expected ([Markdig.Syntax.ListItemBlock])
      $item.Element.Parent | Should-BeNull
    }

    It 'Should have a $null Document (ADR-0015)' {
      $item = ConvertTo-MarkdownListItemBlock -Text 'New Item'
      $item.Document | Should-BeNull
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
      $task = Get-MarkdigListItemTask -ListItem $item.Element
      $task.Checked | Should-BeTrue
    }

    It 'Should default to unchecked for plain -TaskList' {
      $item = ConvertTo-MarkdownListItemBlock -Text 'Buy milk' -TaskList
      $task = Get-MarkdigListItemTask -ListItem $item.Element
      $task.Checked | Should-BeFalse
    }
  }

  Context 'When adding the converted item to a real list' {
    It 'Should render correctly once attached via Add-MarkdownListItemBlock' {
      $doc = Import-Markdown -Content '- Item One'
      $item = $doc | Select-MarkdownListItemBlock
      $list = $doc | Select-MarkdownListBlock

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

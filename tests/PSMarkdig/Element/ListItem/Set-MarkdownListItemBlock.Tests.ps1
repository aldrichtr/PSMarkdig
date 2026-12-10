
Describe 'Set-MarkdownListItemBlock' -Tags @('unit') {
  Context 'When overwriting a plain list item text' {
    It 'Should replace the text and keep rendering correct' {
      $doc = Import-Markdown -Content "- Item One`n- Item Two"
      $first = $doc | Select-MarkdownListItemBlock | Select-Object -First 1
      Set-MarkdownListItemBlock -ListItem $first -Document $doc -Text 'Replaced' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString "- Replaced`n- Item Two"
    }
  }

  Context 'When overwriting removes an existing task-list checkbox' {
    It 'Should remove the checkbox when -TaskList is omitted' {
      $doc = Import-Markdown -Content '- [x] Task checked'
      $item = $doc | Select-MarkdownListItemBlock
      Set-MarkdownListItemBlock -ListItem $item -Document $doc -Text 'Plain now' -Confirm:$false

      $stillTask = $doc | Select-MarkdownListItemBlock -TaskList
      $stillTask | Should-BeNull

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString '- Plain now'
    }
  }

  Context 'When overwriting adds a new task-list checkbox' {
    It 'Should add a checkbox to a previously plain item' {
      $doc = Import-Markdown -Content '- Plain item'
      $item = $doc | Select-MarkdownListItemBlock
      Set-MarkdownListItemBlock -ListItem $item -Document $doc -Text 'Now a task' -TaskList -Checked -Confirm:$false

      $task = $doc | Select-MarkdownListItemBlock -Checked
      Should-HaveType -Actual $task -Expected ([MarkdigElement])
    }
  }

  Context 'When overwriting the last item' {
    It 'Should not add a trailing line break' {
      $doc = Import-Markdown -Content "- Item One`n- Item Two"
      $items = $doc | Select-MarkdownListItemBlock
      $last = $items[1]
      Set-MarkdownListItemBlock -ListItem $last -Document $doc -Text 'Replaced Last' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString "- Item One`n- Replaced Last"
    }
  }

  Context 'When using -PassThru' {
    It 'Should return the overwritten MarkdigElement' {
      $doc = Import-Markdown -Content '- Item One'
      $item = $doc | Select-MarkdownListItemBlock
      $result = Set-MarkdownListItemBlock -ListItem $item -Document $doc -Text 'Changed' -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Syntax.ListItemBlock])
    }

    It 'Should not return anything without -PassThru' {
      $doc = Import-Markdown -Content '- Item One'
      $item = $doc | Select-MarkdownListItemBlock
      $result = Set-MarkdownListItemBlock -ListItem $item -Document $doc -Text 'Changed' -Confirm:$false

      $result | Should-BeNull
    }
  }

  Context 'When -WhatIf is specified' {
    It 'Should not modify the item' {
      $doc = Import-Markdown -Content '- Item One'
      $item = $doc | Select-MarkdownListItemBlock
      Set-MarkdownListItemBlock -ListItem $item -Document $doc -Text 'Changed' -WhatIf

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString '- Item One'
    }
  }
}

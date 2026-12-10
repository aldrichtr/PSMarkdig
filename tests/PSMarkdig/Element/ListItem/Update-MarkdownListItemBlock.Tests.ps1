
Describe 'Update-MarkdownListItemBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = @"
- Item One
- Item Two
- Item Three

- [ ] Task unchecked
- [x] Task checked
"@
  }

  Context 'When updating text on a plain list item' {
    It 'Should change the text and keep rendering correct' {
      $doc = Import-Markdown -Content "- Item One`n- Item Two`n- Item Three"
      $items = $doc | Select-MarkdownListItemBlock
      $middle = $null
      $count = 0
      foreach ($i in $items) {
        $count++
        if ($count -eq 2) { $middle = $i }
      }
      Update-MarkdownListItemBlock -ListItem $middle -Document $doc -Text 'Changed Item' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString "- Item One`n- Changed Item`n- Item Three"
    }

    It 'Should preserve the trailing line break when updating the non-last item' {
      $doc = Import-Markdown -Content "- Item One`n- Item Two"
      $items = $doc | Select-MarkdownListItemBlock
      $first = $null
      foreach ($i in $items) { $first = $i; break }
      Update-MarkdownListItemBlock -ListItem $first -Document $doc -Text 'First Changed' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString "- First Changed`n- Item Two"
    }

    It 'Should not add a trailing line break when updating the last item' {
      $doc = Import-Markdown -Content "- Item One`n- Item Two"
      $items = $doc | Select-MarkdownListItemBlock
      $last = $null
      foreach ($i in $items) { $last = $i }
      Update-MarkdownListItemBlock -ListItem $last -Document $doc -Text 'Last Changed' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString "- Item One`n- Last Changed"
    }
  }

  Context 'When updating text on a task-list item' {
    It 'Should preserve the checkbox and Checked state' {
      $doc = Import-Markdown -Content $markdown
      $item = $doc | Select-MarkdownListItemBlock -Checked
      Update-MarkdownListItemBlock -ListItem $item -Document $doc -Text 'Updated checked text' -Confirm:$false

      $stillTask = $doc | Select-MarkdownListItemBlock -Checked
      Should-HaveType -Actual $stillTask -Expected ([Markdig.Syntax.ListItemBlock])
    }
  }

  Context 'When setting -Checked on an unchecked task item' {
    It 'Should flip the Checked state to true' {
      $doc = Import-Markdown -Content $markdown
      $item = $doc | Select-MarkdownListItemBlock -Unchecked
      Update-MarkdownListItemBlock -ListItem $item -Document $doc -Checked -Confirm:$false

      $nowUnchecked = $doc | Select-MarkdownListItemBlock -Unchecked
      $nowUnchecked | Should-BeNull
    }
  }

  Context 'When setting -Unchecked on a checked task item' {
    It 'Should flip the Checked state to false' {
      $doc = Import-Markdown -Content $markdown
      $item = $doc | Select-MarkdownListItemBlock -Checked
      Update-MarkdownListItemBlock -ListItem $item -Document $doc -Unchecked -Confirm:$false

      $nowChecked = $doc | Select-MarkdownListItemBlock -Checked
      $nowChecked | Should-BeNull
    }
  }

  Context 'When -Checked is used on a plain (non-task) list item' {
    It 'Should have no effect' {
      $doc = Import-Markdown -Content "- Plain item"
      $item = $doc | Select-MarkdownListItemBlock
      Update-MarkdownListItemBlock -ListItem $item -Document $doc -Checked -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString '- Plain item'
    }
  }

  Context 'When using -PassThru' {
    It 'Should return the updated ListItemBlock' {
      $doc = Import-Markdown -Content '- Item One'
      $item = $doc | Select-MarkdownListItemBlock
      $result = Update-MarkdownListItemBlock -ListItem $item -Document $doc -Text 'Changed' -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([Markdig.Syntax.ListItemBlock])
    }

    It 'Should not return anything without -PassThru' {
      $doc = Import-Markdown -Content '- Item One'
      $item = $doc | Select-MarkdownListItemBlock
      $result = Update-MarkdownListItemBlock -ListItem $item -Document $doc -Text 'Changed' -Confirm:$false

      $result | Should-BeNull
    }
  }

  Context 'When -WhatIf is specified' {
    It 'Should not modify the item' {
      $doc = Import-Markdown -Content '- Item One'
      $item = $doc | Select-MarkdownListItemBlock
      Update-MarkdownListItemBlock -ListItem $item -Document $doc -Text 'Changed' -WhatIf

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString '- Item One'
    }
  }
}


Describe 'Add-MarkdownListItemBlock' -Tags @('unit') {
  BeforeAll {
    function Get-FirstList {
      param($Document)
      $Document | Select-MarkdownListBlock | Select-Object -First 1
    }

    function Get-SingleTaskListItem {
      param($Document)
      $result = Select-MarkdownListItemBlock -Element $Document -TaskList
      if ($null -eq $result) {
        return [PSCustomObject]@{ Count = 0; Item = $null }
      }
      if ($result -is [MarkdigElement]) {
        return [PSCustomObject]@{ Count = 1; Item = $result }
      }
      $found = $null
      $count = 0
      foreach ($item in $result) {
        $count++
        $found = $item
      }
      [PSCustomObject]@{ Count = $count; Item = $found }
    }
  }

  Context 'When appending to an unordered list' {
    It 'Should add the new item at the end and render correctly' {
      $doc = Import-Markdown -Content "- Item One`n- Item Two"
      $list = Get-FirstList $doc
      Add-MarkdownListItemBlock -List $list -Text 'Item Three' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString "- Item One`n- Item Two`n- Item Three"
    }
  }

  Context 'When inserting at the beginning' {
    It 'Should add the new item first and render correctly' {
      $doc = Import-Markdown -Content "- Item One`n- Item Two"
      $list = Get-FirstList $doc
      Add-MarkdownListItemBlock -List $list -Text 'Item Zero' -Position 0 -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString "- Item Zero`n- Item One`n- Item Two"
    }
  }

  Context 'When inserting in the middle' {
    It 'Should add the new item between the existing items and render correctly' {
      $doc = Import-Markdown -Content "- Item One`n- Item Two`n- Item Three"
      $list = Get-FirstList $doc
      Add-MarkdownListItemBlock -List $list -Text 'Inserted' -Position 1 -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString "- Item One`n- Inserted`n- Item Two`n- Item Three"
    }
  }

  Context 'When appending to an ordered list' {
    It 'Should continue the numbering and render correctly' {
      $doc = Import-Markdown -Content "1. One`n2. Two"
      $list = Get-FirstList $doc
      Add-MarkdownListItemBlock -List $list -Text 'Three' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString "1. One`n2. Two`n3. Three"
    }
  }

  Context 'When adding multiple items in a row' {
    It 'Should correctly link each new last item' {
      $doc = Import-Markdown -Content '- Item One'
      $list = Get-FirstList $doc
      Add-MarkdownListItemBlock -List $list -Text 'Item Two' -Confirm:$false
      Add-MarkdownListItemBlock -List $list -Text 'Item Three' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString "- Item One`n- Item Two`n- Item Three"
    }
  }

  Context 'When adding a task-list item' {
    It 'Should set the Checked state correctly for -Checked' {
      $doc = Import-Markdown -Content '- Item One'
      $list = Get-FirstList $doc
      Add-MarkdownListItemBlock -List $list -Text 'Buy milk' -TaskList -Checked -Confirm:$false

      $found = Get-SingleTaskListItem $doc
      $found.Count | Should-Be 1
      $task = Get-MarkdigListItemTask -ListItem $found.Item.Element
      $task.Checked | Should-BeTrue
    }

    It 'Should set the Checked state correctly for plain -TaskList' {
      $doc = Import-Markdown -Content '- Item One'
      $list = Get-FirstList $doc
      Add-MarkdownListItemBlock -List $list -Text 'Buy milk' -TaskList -Confirm:$false

      $found = Get-SingleTaskListItem $doc
      $found.Count | Should-Be 1
      $task = Get-MarkdigListItemTask -ListItem $found.Item.Element
      $task.Checked | Should-BeFalse
    }
  }

  Context 'When using -PassThru' {
    It 'Should return the new MarkdigElement' {
      $doc = Import-Markdown -Content '- Item One'
      $list = Get-FirstList $doc
      $result = Add-MarkdownListItemBlock -List $list -Text 'Item Two' -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Syntax.ListItemBlock])
    }

    It 'Should not return anything without -PassThru' {
      $doc = Import-Markdown -Content '- Item One'
      $list = Get-FirstList $doc
      $result = Add-MarkdownListItemBlock -List $list -Text 'Item Two' -Confirm:$false

      $result | Should-BeNull
    }
  }

  Context 'When using the Add-MarkdownListItem alias' {
    It 'Should behave the same as Add-MarkdownListItemBlock' {
      $doc = Import-Markdown -Content '- Item One'
      $list = Get-FirstList $doc
      Add-MarkdownListItem -List $list -Text 'Item Two' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-BeString "- Item One`n- Item Two"
    }
  }

  Context 'When -WhatIf is specified' {
    It 'Should not modify the list' {
      $doc = Import-Markdown -Content '- Item One'
      $list = Get-FirstList $doc
      Add-MarkdownListItemBlock -List $list -Text 'Item Two' -WhatIf

      $list.Element.Count | Should-Be 1
    }
  }
}

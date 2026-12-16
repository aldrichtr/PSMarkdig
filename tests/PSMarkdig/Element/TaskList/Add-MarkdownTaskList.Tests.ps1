
Describe 'Add-MarkdownTaskList' -Tags @('unit') {
  BeforeAll {
    function Get-FirstList {
      param($Document)
      $Document | Select-MarkdownListBlock | Select-Object -First 1
    }
  }

  Context 'When adding an unchecked task-list item' {
    It 'Should append the item and render correctly' {
      $doc = Import-Markdown -Content '- Item One'
      $list = Get-FirstList $doc
      Add-MarkdownTaskList -List $list -Text 'Buy milk' -Confirm:$false

      $task = $doc | Select-MarkdownTaskList -Unchecked
      Should-HaveType -Actual $task -Expected ([MarkdigElement])
    }
  }

  Context 'When adding a checked task-list item' {
    It 'Should set the Checked state to true' {
      $doc = Import-Markdown -Content '- Item One'
      $list = Get-FirstList $doc
      Add-MarkdownTaskList -List $list -Text 'Buy milk' -Checked -Confirm:$false

      $task = $doc | Select-MarkdownTaskList -Checked
      Should-HaveType -Actual $task -Expected ([MarkdigElement])
    }
  }

  Context 'When inserting at a specific position' {
    It 'Should insert the item at that position' {
      $doc = Import-Markdown -Content "- Item One`n- Item Two"
      $list = Get-FirstList $doc
      Add-MarkdownTaskList -List $list -Text 'Buy milk' -Position 0 -Confirm:$false

      $items = $doc | Select-MarkdownListItemBlock
      $first = ConvertFrom-MarkdownListItemBlock -ListItem $items[0]
      $first | Should-MatchString 'Buy milk'
    }
  }

  Context 'Hiding the ListItemBlock plumbing' {
    It 'Should produce an item indistinguishable from Add-MarkdownListItemBlock -TaskList' {
      $docViaTaskList = Import-Markdown -Content '- Item One'
      $listA = Get-FirstList $docViaTaskList
      Add-MarkdownTaskList -List $listA -Text 'Buy milk' -Checked -Confirm:$false

      $docViaListItemBlock = Import-Markdown -Content '- Item One'
      $listB = Get-FirstList $docViaListItemBlock
      Add-MarkdownListItemBlock -List $listB -Text 'Buy milk' -TaskList -Checked -Confirm:$false

      $textA = ConvertFrom-MarkdownListItemBlock -ListItem ($docViaTaskList | Select-MarkdownListItemBlock -TaskList)
      $textB = ConvertFrom-MarkdownListItemBlock -ListItem ($docViaListItemBlock | Select-MarkdownListItemBlock -TaskList)
      $textA | Should-BeString $textB
    }
  }

  Context 'When using -PassThru' {
    It 'Should return the new MarkdigElement' {
      $doc = Import-Markdown -Content '- Item One'
      $list = Get-FirstList $doc
      $result = Add-MarkdownTaskList -List $list -Text 'Buy milk' -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Syntax.ListItemBlock])
    }

    It 'Should not return anything without -PassThru' {
      $doc = Import-Markdown -Content '- Item One'
      $list = Get-FirstList $doc
      $result = Add-MarkdownTaskList -List $list -Text 'Buy milk' -Confirm:$false

      $result | Should-BeNull
    }
  }

  Context 'When -WhatIf is specified' {
    It 'Should not modify the list' {
      $doc = Import-Markdown -Content '- Item One'
      $list = Get-FirstList $doc
      Add-MarkdownTaskList -List $list -Text 'Buy milk' -WhatIf

      $list.Element.Count | Should-Be 1
    }
  }
}

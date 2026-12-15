
Describe 'ConvertFrom-MarkdownTaskList' -Tags @('unit') {
  Context 'When converting a checked task-list item' {
    It 'Should return Checked = $true and the text without the marker' {
      $doc = Import-Markdown -Content '- [x] Task checked'
      $item = $doc | Select-MarkdownTaskList
      $result = ConvertFrom-MarkdownTaskList -TaskItem $item

      $result.PSTypeNames | Should-Any { $_ -eq 'PSMarkdig.TaskListItem' }
      $result.Checked | Should-BeTrue
      $result.Text | Should-Be 'Task checked'
    }
  }

  Context 'When converting an unchecked task-list item' {
    It 'Should return Checked = $false and the text without the marker' {
      $doc = Import-Markdown -Content '- [ ] Task unchecked'
      $item = $doc | Select-MarkdownTaskList
      $result = ConvertFrom-MarkdownTaskList -TaskItem $item

      $result.Checked | Should-BeFalse
      $result.Text | Should-Be 'Task unchecked'
    }
  }

  Context 'When converting an item with a link' {
    It 'Should recreate the markdown link syntax by default' {
      $doc = Import-Markdown -Content '- [ ] See [a link](https://example.com) for details'
      $item = $doc | Select-MarkdownTaskList
      $result = ConvertFrom-MarkdownTaskList -TaskItem $item

      $result.Text | Should-MatchString '\[a link\]\(https://example.com\)'
    }

    It 'Should return only the link text with -NoLink' {
      $doc = Import-Markdown -Content '- [ ] See [a link](https://example.com) for details'
      $item = $doc | Select-MarkdownTaskList
      $result = ConvertFrom-MarkdownTaskList -TaskItem $item -NoLink

      $result.Text | Should-NotMatchString 'https://example.com'
      $result.Text | Should-MatchString 'a link'
    }
  }

  Context 'When the item is not a task-list item' {
    It 'Should return Checked = $null and warn' {
      $doc = Import-Markdown -Content '- Plain item'
      $item = $doc | Select-MarkdownListItemBlock
      $result = ConvertFrom-MarkdownTaskList -TaskItem $item -WarningVariable warnings -WarningAction SilentlyContinue

      $result.Checked | Should-BeNull
      $result.Text | Should-Be 'Plain item'
      @($warnings).Count | Should-Be 1
    }
  }

  Context 'When the item is the non-last item (has a trailing line break)' {
    It 'Should not include the line break artifact in the text' {
      $doc = Import-Markdown -Content "- [ ] Item One`n- [x] Item Two"
      $first = $doc | Select-MarkdownTaskList | Select-Object -First 1
      $result = ConvertFrom-MarkdownTaskList -TaskItem $first

      $result.Text | Should-Be 'Item One'
    }
  }
}

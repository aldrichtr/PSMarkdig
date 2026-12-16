
Describe 'Select-MarkdownTaskList' -Tags @('unit') {
  BeforeAll {
    $markdown = @"
* Item One
* Item Two
  * Nested Item

- [ ] Task unchecked
- [x] Task checked
- Plain item
"@
    $doc = Import-Markdown -Content $markdown
  }

  Context 'When getting all task-list items' {
    It 'Should return only items with a checkbox, without the caller specifying -TaskList' {
      $items = $doc | Select-MarkdownTaskList
      @($items).Count | Should-Be 2
      $items | Should-All { $_ -is [MarkdigElement] -and $_.Element -is [Markdig.Syntax.ListItemBlock] }
    }

    It 'Should match Select-MarkdownListItemBlock -TaskList exactly' {
      $viaTaskList = @($doc | Select-MarkdownTaskList) | ForEach-Object { $_.Element }
      $viaListItemBlock = @($doc | Select-MarkdownListItemBlock -TaskList) | ForEach-Object { $_.Element }
      @($viaTaskList).Count | Should-Be @($viaListItemBlock).Count
      for ($i = 0; $i -lt @($viaTaskList).Count; $i++) {
        [object]::ReferenceEquals($viaTaskList[$i], $viaListItemBlock[$i]) | Should-BeTrue
      }
    }
  }

  Context 'When filtering by Checked state' {
    It 'Should return only checked items for -Checked' {
      $items = $doc | Select-MarkdownTaskList -Checked
      @($items).Count | Should-Be 1
    }

    It 'Should return only unchecked items for -Unchecked' {
      $items = $doc | Select-MarkdownTaskList -Unchecked
      @($items).Count | Should-Be 1
    }
  }

  Context 'When scoped to a single ListBlock' {
    It 'Should return only task items from that list' {
      $list = $doc | Select-MarkdownListBlock | Select-Object -Last 1
      # second top-level list (bullet "-") holds the 3 task/plain items; the first (bullet
      # "*") holds the 2 plain items plus their own nested sub-list
      $items = Select-MarkdownTaskList -Element $list
      @($items).Count | Should-Be 2
    }
  }

  Context 'When document has no task-list items' {
    It 'Should return nothing' {
      $noTaskDoc = Import-Markdown -Content '- Plain item'
      $result = $noTaskDoc | Select-MarkdownTaskList
      $result | Should-BeNull
    }
  }
}

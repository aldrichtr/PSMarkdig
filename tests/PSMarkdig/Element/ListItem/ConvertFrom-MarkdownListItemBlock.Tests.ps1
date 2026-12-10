
Describe 'ConvertFrom-MarkdownListItemBlock' -Tags @('unit') {
  Context 'When converting a plain list item' {
    It 'Should return the item text' {
      $doc = Import-Markdown -Content '- Item One'
      $item = $doc | Select-MarkdownListItemBlock
      $text = ConvertFrom-MarkdownListItemBlock -ListItem $item
      $text | Should-BeString ' Item One'
    }
  }

  Context 'When converting a task-list item' {
    It 'Should include the checkbox marker for a checked item' {
      $doc = Import-Markdown -Content '- [x] Task checked'
      $item = $doc | Select-MarkdownListItemBlock
      $text = ConvertFrom-MarkdownListItemBlock -ListItem $item
      $text | Should-MatchString '\[x\]'
      $text | Should-MatchString 'Task checked'
    }

    It 'Should include the checkbox marker for an unchecked item' {
      $doc = Import-Markdown -Content '- [ ] Task unchecked'
      $item = $doc | Select-MarkdownListItemBlock
      $text = ConvertFrom-MarkdownListItemBlock -ListItem $item
      $text | Should-MatchString '\[ \]'
      $text | Should-MatchString 'Task unchecked'
    }
  }

  Context 'When converting an item with a link' {
    It 'Should recreate the markdown link syntax by default' {
      $doc = Import-Markdown -Content '- See [a link](https://example.com) for details'
      $item = $doc | Select-MarkdownListItemBlock
      $text = ConvertFrom-MarkdownListItemBlock -ListItem $item
      $text | Should-MatchString '\[a link\]\(https://example.com\)'
    }

    It 'Should return only the link text with -NoLink' {
      $doc = Import-Markdown -Content '- See [a link](https://example.com) for details'
      $item = $doc | Select-MarkdownListItemBlock
      $text = ConvertFrom-MarkdownListItemBlock -ListItem $item -NoLink
      $text | Should-NotMatchString 'https://example.com'
      $text | Should-MatchString 'a link'
    }
  }

  Context 'When the item is the non-last item (has a trailing line break)' {
    It 'Should not include the line break artifact in the text' {
      $doc = Import-Markdown -Content "- Item One`n- Item Two"
      $items = $doc | Select-MarkdownListItemBlock
      $first = $null
      foreach ($i in $items) { $first = $i; break }
      $text = ConvertFrom-MarkdownListItemBlock -ListItem $first
      $text.Trim() | Should-Be 'Item One'
    }
  }
}

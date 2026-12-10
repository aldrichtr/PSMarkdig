
Describe 'ConvertFrom-MarkdownListBlock' -Tags @('unit') {
  Context 'When converting a plain unordered list' {
    BeforeAll {
      $doc = Import-Markdown -Content "- Item one`n- Item two`n- Item three"
      $result = $doc | Select-MarkdownListBlock | ConvertFrom-MarkdownListBlock
    }

    It 'Should report IsOrdered as false' {
      $result.IsOrdered | Should-BeFalse
    }

    It 'Should report the bullet type' {
      $result.BulletType | Should-Be '-'
    }

    It 'Should return the item text for each item' {
      $result.Items.Count | Should-Be 3
      $result.Items[0] | Should-MatchString 'Item one'
      $result.Items[1] | Should-MatchString 'Item two'
      $result.Items[2] | Should-MatchString 'Item three'
    }
  }

  Context 'When converting a plain ordered list' {
    BeforeAll {
      $doc = Import-Markdown -Content "1. First`n2. Second"
      $result = $doc | Select-MarkdownListBlock | ConvertFrom-MarkdownListBlock
    }

    It 'Should report IsOrdered as true' {
      $result.IsOrdered | Should-BeTrue
    }

    It 'Should report the starting number' {
      $result.OrderedStart | Should-Be '1'
    }

    It 'Should return the item text for each item' {
      $result.Items[0] | Should-MatchString 'First'
      $result.Items[1] | Should-MatchString 'Second'
    }
  }

  Context 'When an item has nested emphasis' {
    It 'Should flatten nested emphasis correctly, unlike a naive .Content read' {
      $doc = Import-Markdown -Content '- **Bold *nested* mix** item'
      $result = $doc | Select-MarkdownListBlock | ConvertFrom-MarkdownListBlock
      $result.Items[0] | Should-MatchString 'Bold'
      $result.Items[0] | Should-MatchString 'nested'
      $result.Items[0] | Should-MatchString 'mix'
      $result.Items[0] | Should-NotMatchString 'System.Object'
    }
  }

  Context 'When an item contains a link' {
    BeforeAll {
      $doc = Import-Markdown -Content '- See [a link](https://example.com) for details'
    }

    It 'Should recreate the markdown link syntax by default' {
      $result = $doc | Select-MarkdownListBlock | ConvertFrom-MarkdownListBlock
      $result.Items[0] | Should-MatchString '\[a link\]\(https://example.com\)'
    }

    It 'Should return only the link text with -NoLink' {
      $result = $doc | Select-MarkdownListBlock | ConvertFrom-MarkdownListBlock -NoLink
      $result.Items[0] | Should-MatchString 'a link'
      $result.Items[0] | Should-NotMatchString 'https://example.com'
    }
  }

  Context 'When using -AsHashtable' {
    It 'Should return a hashtable instead of a PSCustomObject' {
      $doc = Import-Markdown -Content '- Item one'
      $result = $doc | Select-MarkdownListBlock | ConvertFrom-MarkdownListBlock -AsHashtable
      Should-HaveType -Actual $result -Expected ([hashtable])
    }
  }

  Context 'When converting a single-item list' {
    It 'Should still return Items as a collection' {
      $doc = Import-Markdown -Content '- Only item'
      $result = $doc | Select-MarkdownListBlock | ConvertFrom-MarkdownListBlock
      @($result.Items).Count | Should-Be 1
    }
  }
}

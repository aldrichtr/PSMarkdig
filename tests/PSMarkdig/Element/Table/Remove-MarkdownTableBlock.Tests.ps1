
Describe 'Remove-MarkdownTableBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = @"
# Heading

| A | B |
| --- | --- |
| 1 | 2 |

Some trailing text.
"@
  }

  Context 'When removing the only table' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $doc | Select-MarkdownTableBlock | Remove-MarkdownTableBlock -Confirm:$false
    }

    It 'Should no longer contain a table' {
      $remaining = $doc | Select-MarkdownTableBlock
      $remaining | Should-BeNull
    }

    It 'Should keep the surrounding blocks' {
      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '# Heading'
      $rendered | Should-MatchString 'Some trailing text\.'
    }
  }

  Context 'When removing one of several tables' {
    It 'Should remove only the targeted table' {
      $doc = Import-Markdown -Content "| A |`n| --- |`n| 1 |`n`n| B |`n| --- |`n| 2 |"
      $tables = @($doc | Select-MarkdownTableBlock)
      $tables[0] | Remove-MarkdownTableBlock -Confirm:$false

      $remaining = @($doc | Select-MarkdownTableBlock)
      $remaining.Count | Should-Be 1
    }
  }

  Context 'When using the Remove-MarkdownTable alias' {
    It 'Should behave the same as Remove-MarkdownTableBlock' {
      $doc = Import-Markdown -Content $markdown
      $doc | Select-MarkdownTableBlock | Remove-MarkdownTable -Confirm:$false
      $doc | Select-MarkdownTableBlock | Should-BeNull
    }
  }

  Context 'When -WhatIf is given' {
    It 'Should not remove the table' {
      $doc = Import-Markdown -Content $markdown
      $doc | Select-MarkdownTableBlock | Remove-MarkdownTableBlock -WhatIf

      $doc | Select-MarkdownTableBlock | Should-NotBeNull
    }
  }
}


Describe 'Set-MarkdownListBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = @"
# Title

- A
- B
- C

Trailer
"@
  }

  Context 'When overwriting items wholesale' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      # Pass as an argument, not piped: piping a *stored* ListBlock variable would
      # unroll it into its ListItemBlock children before the function ever saw it,
      # because the pipe operator enumerates any IEnumerable left-hand value.
      # See Remove-MarkdownListBlock's .NOTES / ADR-0014.
      $list = $doc | Select-MarkdownListBlock
      Set-MarkdownListBlock -List $list -Document $doc -Items 'X', 'Y'
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should replace the list items' {
      $rendered | Should-MatchString 'X'
      $rendered | Should-MatchString 'Y'
    }

    It 'Should not contain the original items' {
      $rendered | Should-NotMatchString 'Item one'
      $rendered | Should-NotMatchString '(?m)^- A$'
    }

    It 'Should keep the same number of top-level blocks' {
      $doc.Ast.Count | Should-Be 3
    }
  }

  Context 'When overwriting with an ordered list' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $list = $doc | Select-MarkdownListBlock
      Set-MarkdownListBlock -List $list -Document $doc -Items 'First', 'Second' -Ordered -StartNumber 5
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should render as an ordered list starting at the given number' {
      $rendered | Should-MatchString '5\. First'
      $rendered | Should-MatchString '6\. Second'
    }
  }

  Context 'When the list does not belong to the document' {
    It 'Should throw' {
      $docA = Import-Markdown -Content "- A`n- B"
      $docB = Import-Markdown -Content "- C`n- D"
      $listB = $docB | Select-MarkdownListBlock
      {
        Set-MarkdownListBlock -List $listB -Document $docA -Items 'X'
      } | Should-Throw
    }
  }

  Context 'When using -PassThru' {
    It 'Should return the new ListBlock' {
      $doc = Import-Markdown -Content $markdown
      $list = $doc | Select-MarkdownListBlock
      $result = Set-MarkdownListBlock -List $list -Document $doc -Items 'Z' -PassThru
      Should-HaveType -Actual $result -Expected ([Markdig.Syntax.ListBlock])
    }
  }

  It 'honors -WhatIf' {
    $doc = Import-Markdown -Content $markdown
    $originalCount = $doc.Ast.Count
    $list = $doc | Select-MarkdownListBlock
    Set-MarkdownListBlock -List $list -Document $doc -Items 'Nope' -WhatIf
    $doc.Ast.Count | Should-Be $originalCount
    $rendered = $doc | Write-MarkdownElement
    $rendered | Should-MatchString '(?m)^- A$'
  }

  It 'requires -Items' {
    $doc = Import-Markdown -Content $markdown
    $list = $doc | Select-MarkdownListBlock
    { Set-MarkdownListBlock -List $list -Document $doc } | Should-Throw
  }
}

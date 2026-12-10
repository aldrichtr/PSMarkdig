
Describe 'Remove-MarkdownListBlock' -Tags @('unit') {
  BeforeAll {
    $markdown = @"
# Title

- Item one
- Item two

Some text.

1. First
2. Second

### Subsection
"@
  }

  Context 'When removing a specific list' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $originalCount = $doc.Ast.Count
      # Array-index into the result rather than Where-Object: ListBlock is itself
      # IEnumerable, so a cmdlet (e.g. Where-Object) re-emitting a single matched
      # ListBlock would unroll it into its ListItemBlock children on output.
      $lists = $doc | Select-MarkdownListBlock
      $unorderedList = $lists[0]
      # Pass as an argument, not piped: piping a *stored* ListBlock variable
      # (`$unorderedList | Remove-MarkdownListBlock`) would unroll it into its
      # ListItemBlock children before the function ever saw it, because the
      # pipe operator enumerates any IEnumerable left-hand value - this is
      # standard PowerShell pipe semantics, not something the function can
      # guard against. See Remove-MarkdownListBlock's .NOTES.
      Remove-MarkdownListBlock -List $unorderedList
    }

    It 'Should reduce the block count' {
      $doc.Ast.Count | Should-BeLessThan $originalCount
    }

    It 'Should no longer contain the unordered list' {
      # Only one list remains, so Select-MarkdownListBlock now returns a scalar
      # ListBlock - check its properties directly, don't wrap it in @() first.
      $remaining = $doc | Select-MarkdownListBlock
      $remaining.IsOrdered | Should-BeTrue
    }
  }

  Context 'When removing multiple lists' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      # Unbroken pipeline chain: Select-MarkdownListBlock's output flows directly
      # into Remove-MarkdownListBlock without being captured into a variable first,
      # so no unroll happens at the pipe.
      $doc | Select-MarkdownListBlock | Remove-MarkdownListBlock
    }

    It 'Should remove all lists' {
      $remaining = $doc | Select-MarkdownListBlock
      $remaining | Should-BeNull
    }

    It 'Should still have the headings' {
      $headings = $doc | Select-MarkdownHeadingBlock
      @($headings).Count | Should-Be 2
    }
  }

  Context 'Roundtrip rendering after remove' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $lists = $doc | Select-MarkdownListBlock
      $orderedList = $lists[1]
      Remove-MarkdownListBlock -List $orderedList
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should not contain the removed list in output' {
      $rendered | Should-NotMatchString 'First'
      $rendered | Should-NotMatchString 'Second'
    }

    It 'Should still contain the remaining list' {
      $rendered | Should-MatchString 'Item one'
    }
  }

  It 'honors -WhatIf' {
    $doc = Import-Markdown -Content $markdown
    $originalCount = $doc.Ast.Count
    $doc | Select-MarkdownListBlock | Remove-MarkdownListBlock -WhatIf
    $doc.Ast.Count | Should-Be $originalCount
  }
}

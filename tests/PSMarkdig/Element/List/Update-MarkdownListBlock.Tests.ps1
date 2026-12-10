
Describe 'Update-MarkdownListBlock' -Tags @('unit') {
  Context 'When converting unordered to ordered' {
    BeforeAll {
      $doc = Import-Markdown -Content "- A`n- B`n- C"
      # Pass as an argument, not piped: piping a *stored* ListBlock variable would
      # unroll it into its ListItemBlock children before the function ever saw it,
      # because the pipe operator enumerates any IEnumerable left-hand value.
      # See Remove-MarkdownListBlock's .NOTES / ADR-0014.
      $list = $doc | Select-MarkdownListBlock
      Update-MarkdownListBlock -List $list -Ordered
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should mark the list as ordered' {
      $list.IsOrdered | Should-BeTrue
    }

    It 'Should default the start number to 1' {
      $list.OrderedStart | Should-Be '1'
    }

    It 'Should render with sequential numbers' {
      $rendered | Should-MatchString '1\. A'
      $rendered | Should-MatchString '2\. B'
      $rendered | Should-MatchString '3\. C'
    }
  }

  Context 'When converting ordered to unordered' {
    BeforeAll {
      $doc = Import-Markdown -Content "1. A`n2. B`n3. C"
      $list = $doc | Select-MarkdownListBlock
      Update-MarkdownListBlock -List $list -Unordered -BulletType '*'
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should mark the list as unordered' {
      $list.IsOrdered | Should-BeFalse
    }

    It 'Should use the given bullet type' {
      $list.BulletType | Should-Be '*'
    }

    It 'Should render with the given bullet character' {
      $rendered | Should-MatchString '\* A'
      $rendered | Should-MatchString '\* B'
      $rendered | Should-MatchString '\* C'
    }
  }

  Context 'When changing only the start number of an already-ordered list' {
    BeforeAll {
      $doc = Import-Markdown -Content "1. A`n2. B`n3. C"
      $list = $doc | Select-MarkdownListBlock
      Update-MarkdownListBlock -List $list -StartNumber 10
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should renumber starting from the new start number' {
      $rendered | Should-MatchString '10\. A'
      $rendered | Should-MatchString '11\. B'
      $rendered | Should-MatchString '12\. C'
    }
  }

  Context 'When changing only the ordered delimiter' {
    BeforeAll {
      $doc = Import-Markdown -Content "1. A`n2. B"
      $list = $doc | Select-MarkdownListBlock
      Update-MarkdownListBlock -List $list -OrderedDelimiter ')'
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should render with the new delimiter' {
      $rendered | Should-MatchString '1\) A'
      $rendered | Should-MatchString '2\) B'
    }
  }

  Context 'When using -PassThru' {
    It 'Should return the ListBlock' {
      $doc = Import-Markdown -Content "- A`n- B"
      $list = $doc | Select-MarkdownListBlock
      $result = Update-MarkdownListBlock -List $list -BulletType '*' -PassThru
      Should-HaveType -Actual $result -Expected ([Markdig.Syntax.ListBlock])
    }
  }

  Context 'When given conflicting switches' {
    It 'Should throw for -Ordered and -Unordered together' {
      $doc = Import-Markdown -Content "- A`n- B"
      $list = $doc | Select-MarkdownListBlock
      {
        Update-MarkdownListBlock -List $list -Ordered -Unordered
      } | Should-Throw
    }

    It 'Should throw for -Loose and -Tight together' {
      $doc = Import-Markdown -Content "- A`n- B"
      $list = $doc | Select-MarkdownListBlock
      {
        Update-MarkdownListBlock -List $list -Loose -Tight
      } | Should-Throw
    }
  }

  It 'honors -WhatIf' {
    $doc = Import-Markdown -Content "- A`n- B"
    $list = $doc | Select-MarkdownListBlock
    Update-MarkdownListBlock -List $list -Ordered -WhatIf
    $list.IsOrdered | Should-BeFalse
  }
}

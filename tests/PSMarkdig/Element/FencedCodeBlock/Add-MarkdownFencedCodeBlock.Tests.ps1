
Describe 'Add-MarkdownFencedCodeBlock' -Tags @('unit', 'Element', 'FencedCodeBlock') {
  BeforeAll {
    $markdown = @"
# Existing Title

Some content here.
"@
  }

  Context 'When appending a fenced code block at the end' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $originalCount = $doc.Ast.Count
      $doc | Add-MarkdownFencedCodeBlock -Code 'Get-Process' -Language powershell
    }

    It 'Should add a block to the document' {
      $doc.Ast.Count | Should-Be ($originalCount + 1)
    }

    It 'Should add a FencedCodeBlock as the last element' {
      $last = $doc.Ast[$doc.Ast.Count - 1]
      $last | Should-HaveType ([Markdig.Syntax.FencedCodeBlock])
    }

    It 'Should set the language info string' {
      $last = $doc.Ast[$doc.Ast.Count - 1]
      $last.Info | Should-Be 'powershell'
    }

    It 'Should set the code content' {
      $last = $doc.Ast[$doc.Ast.Count - 1]
      $last.Lines.ToString() | Should-Be 'Get-Process'
    }
  }

  Context 'When inserting at a specific position' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $doc | Add-MarkdownFencedCodeBlock -Code 'print(1)' -Language python -Position 0
    }

    It 'Should insert at position 0' {
      $first = $doc.Ast[0]
      $first | Should-HaveType ([Markdig.Syntax.FencedCodeBlock])
      $first.Info | Should-Be 'python'
    }
  }

  Context 'Roundtrip rendering after add' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $doc | Add-MarkdownFencedCodeBlock -Code 'Get-Service' -Language powershell
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should contain the new fenced code block in rendered output' {
      $rendered | Should-MatchString '```powershell'
      $rendered | Should-MatchString 'Get-Service'
    }

    It 'Should still contain the original heading' {
      $rendered | Should-MatchString '# Existing Title'
    }
  }

  Context 'When no -Language is given' {
    It 'Should produce a fenced code block with no info string' {
      $doc = Import-Markdown -Content $markdown
      $doc | Add-MarkdownFencedCodeBlock -Code 'plain text'
      $last = $doc.Ast[$doc.Ast.Count - 1]
      [string]::IsNullOrEmpty($last.Info) | Should-BeTrue
    }
  }

  Context 'When using -PassThru' {
    It 'Should return the document' {
      $doc = Import-Markdown -Content $markdown
      $result = $doc | Add-MarkdownFencedCodeBlock -Code 'x' -PassThru
      Should-HaveType -Actual $result -Expected ([MarkdigDocument])
    }
  }

  It 'honors -WhatIf' {
    $doc = Import-Markdown -Content $markdown
    $originalCount = $doc.Ast.Count
    $doc | Add-MarkdownFencedCodeBlock -Code 'Nope' -WhatIf
    $doc.Ast.Count | Should-Be $originalCount
  }
}

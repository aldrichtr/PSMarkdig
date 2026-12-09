
Describe 'Update-MarkdownFencedCodeBlock' -Tags @('unit', 'Element', 'FencedCodeBlock') {
  BeforeAll {
    $markdown = @"
# Title

``````powershell
Get-Process
``````

``````python
print(1)
``````
"@
  }

  Context 'When changing the code content' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $ps = $doc | Select-MarkdownFencedCodeBlock -Language powershell | Select-Object -First 1
      $ps | Update-MarkdownFencedCodeBlock -Code 'Get-Service' -Document $doc
    }

    It 'Should change the code content' {
      $ps.Lines.ToString() | Should-Be 'Get-Service'
    }

    It 'Should not change the language' {
      $ps.Info | Should-Be 'powershell'
    }
  }

  Context 'When changing the language' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $py = $doc | Select-MarkdownFencedCodeBlock -Language python | Select-Object -First 1
      $py | Update-MarkdownFencedCodeBlock -Language python3 -Document $doc
    }

    It 'Should change the language' {
      $py.Info | Should-Be 'python3'
    }

    It 'Should not change the code content' {
      $py.Lines.ToString() | Should-Be 'print(1)'
    }
  }

  Context 'When changing both code and language' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $ps = $doc | Select-MarkdownFencedCodeBlock -Language powershell | Select-Object -First 1
      $ps | Update-MarkdownFencedCodeBlock -Code 'Get-Item .' -Language pwsh -Document $doc
    }

    It 'Should update both code and language' {
      $ps.Lines.ToString() | Should-Be 'Get-Item .'
      $ps.Info | Should-Be 'pwsh'
    }
  }

  Context 'Roundtrip rendering after update' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $py = $doc | Select-MarkdownFencedCodeBlock -Language python | Select-Object -First 1
      $py | Update-MarkdownFencedCodeBlock -Code 'print(2)' -Language python3 -Document $doc
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should render the updated language and code' {
      $rendered | Should-MatchString '```python3'
      $rendered | Should-MatchString 'print\(2\)'
    }

    It 'Should not contain the original code' {
      $rendered | Should-NotMatchString 'print\(1\)'
    }

    It 'Should still contain the unrelated fenced code block' {
      $rendered | Should-MatchString '```powershell'
      $rendered | Should-MatchString 'Get-Process'
    }
  }

  Context 'When using -PassThru' {
    It 'Should return the fenced code block' {
      $doc = Import-Markdown -Content $markdown
      $ps = $doc | Select-MarkdownFencedCodeBlock -Language powershell | Select-Object -First 1
      $result = $ps | Update-MarkdownFencedCodeBlock -Code 'x' -Document $doc -PassThru
      Should-HaveType -Actual $result -Expected ([Markdig.Syntax.FencedCodeBlock])
    }
  }

  It 'honors -WhatIf' {
    $doc = Import-Markdown -Content $markdown
    $ps = $doc | Select-MarkdownFencedCodeBlock -Language powershell | Select-Object -First 1
    $ps | Update-MarkdownFencedCodeBlock -Code 'Nope' -Document $doc -WhatIf
    $ps.Lines.ToString() | Should-Be 'Get-Process'
  }
}

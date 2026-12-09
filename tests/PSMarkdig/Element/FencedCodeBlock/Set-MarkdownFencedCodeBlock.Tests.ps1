
Describe 'Set-MarkdownFencedCodeBlock' -Tags @('unit', 'Element', 'FencedCodeBlock') {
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

  Context 'When overwriting code and language' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $py = $doc | Select-MarkdownFencedCodeBlock -Language python | Select-Object -First 1
      $py | Set-MarkdownFencedCodeBlock -Code 'print(2)' -Language python3 -Document $doc
    }

    It 'Should change the code content' {
      $py.Lines.ToString() | Should-Be 'print(2)'
    }

    It 'Should change the language' {
      $py.Info | Should-Be 'python3'
    }
  }

  Context 'Roundtrip rendering after set' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $py = $doc | Select-MarkdownFencedCodeBlock -Language python | Select-Object -First 1
      $py | Set-MarkdownFencedCodeBlock -Code 'print(2)' -Language python3 -Document $doc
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
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $ps = $doc | Select-MarkdownFencedCodeBlock -Language powershell | Select-Object -First 1
      $result = $ps | Set-MarkdownFencedCodeBlock -Code 'Get-Item .' -Language pwsh -Document $doc -PassThru
    }

    It 'Should return the fenced code block' {
      $result | Should-HaveType ([Markdig.Syntax.FencedCodeBlock])
    }
  }

  It 'honors -WhatIf' {
    $doc = Import-Markdown -Content $markdown
    $ps = $doc | Select-MarkdownFencedCodeBlock -Language powershell | Select-Object -First 1
    $ps | Set-MarkdownFencedCodeBlock -Code 'Nope' -Language nope -Document $doc -WhatIf
    $ps.Lines.ToString() | Should-Be 'Get-Process'
    $ps.Info | Should-Be 'powershell'
  }

  It 'requires both -Code and -Language' {
    $doc = Import-Markdown -Content $markdown
    $ps = $doc | Select-MarkdownFencedCodeBlock -Language powershell | Select-Object -First 1
    { $ps | Set-MarkdownFencedCodeBlock -Code 'x' -Document $doc } | Should-Throw
  }
}

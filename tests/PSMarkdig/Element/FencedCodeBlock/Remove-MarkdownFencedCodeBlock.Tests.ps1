
Describe 'Remove-MarkdownFencedCodeBlock' -Tags @('unit', 'Element', 'FencedCodeBlock') {
  BeforeAll {
    $markdown = @"
# Title

``````powershell
Get-Process
``````

Content one.

``````python
print(1)
``````

Content two.

``````json
{}
``````
"@
  }

  Context 'When removing a specific fenced code block' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $originalCount = $doc.Ast.Count
      $json = $doc | Select-MarkdownFencedCodeBlock -Language json | Select-Object -First 1
      $json | Remove-MarkdownFencedCodeBlock -Document $doc
    }

    It 'Should reduce the block count' {
      $doc.Ast.Count | Should-BeLessThan $originalCount
    }

    It 'Should no longer contain the json fenced code block' {
      $remaining = $doc | Select-MarkdownFencedCodeBlock -Language json
      $remaining | Should-BeNull
    }
  }

  Context 'When removing multiple fenced code blocks' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $doc | Select-MarkdownFencedCodeBlock -Language powershell, python | Remove-MarkdownFencedCodeBlock -Document $doc
    }

    It 'Should remove all matching fenced code blocks' {
      $remaining = $doc | Select-MarkdownFencedCodeBlock -Language powershell, python
      $remaining | Should-BeNull
    }

    It 'Should still have the json block' {
      $json = $doc | Select-MarkdownFencedCodeBlock -Language json
      @($json).Count | Should-Be 1
    }
  }

  Context 'Roundtrip rendering after remove' {
    BeforeAll {
      $doc = Import-Markdown -Content $markdown
      $doc | Select-MarkdownFencedCodeBlock -Language json | Remove-MarkdownFencedCodeBlock -Document $doc
      $rendered = $doc | Write-MarkdownElement
    }

    It 'Should not contain the removed fenced code block in output' {
      $rendered | Should-NotMatchString '```json'
    }

    It 'Should still contain the remaining fenced code blocks' {
      $rendered | Should-MatchString '```powershell'
      $rendered | Should-MatchString '```python'
    }
  }

  It 'honors -WhatIf' {
    $doc = Import-Markdown -Content $markdown
    $originalCount = $doc.Ast.Count
    $doc | Select-MarkdownFencedCodeBlock -Language json | Remove-MarkdownFencedCodeBlock -Document $doc -WhatIf
    $doc.Ast.Count | Should-Be $originalCount
  }
}

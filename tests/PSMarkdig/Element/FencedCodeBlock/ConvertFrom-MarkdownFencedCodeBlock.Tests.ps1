
Describe 'ConvertFrom-MarkdownFencedCodeBlock' -Tags @('unit', 'Element', 'FencedCodeBlock') {
  BeforeAll {
    $markdown = @"
``````powershell
Get-Process
Get-Service
``````

``````python
print(1)
``````
"@
    $doc = Import-Markdown -Content $markdown
  }

  Context 'When the fenced code block has a language' {
    BeforeAll {
      $ps = $doc | Select-MarkdownFencedCodeBlock -Language powershell | Select-Object -First 1
    }

    It 'Should return the code content' {
      $ps | ConvertFrom-MarkdownFencedCodeBlock | Should-Be "Get-Process`nGet-Service"
    }
  }

  Context 'When using -AsObject' {
    BeforeAll {
      $py = $doc | Select-MarkdownFencedCodeBlock -Language python | Select-Object -First 1
      $result = $py | ConvertFrom-MarkdownFencedCodeBlock -AsObject
    }

    It 'Should return an object with Language and Code' {
      $result.Language | Should-Be 'python'
      $result.Code | Should-Be 'print(1)'
    }
  }

  Context 'When converting multiple fenced code blocks from the pipeline' {
    It 'Should not accumulate text across items' {
      $results = $doc | Select-MarkdownFencedCodeBlock | ConvertFrom-MarkdownFencedCodeBlock
      @($results) | Should-BeCollection @("Get-Process`nGet-Service", 'print(1)')
    }
  }
}


Describe 'Select-MarkdownFencedCodeBlock' -Tags @('unit', 'Element', 'FencedCodeBlock') {
  BeforeAll {
    $markdown = @"
# Code Examples

``````powershell
Get-Process | Where-Object { `$_.CPU -gt 100 }
``````

Some text between blocks.

``````python
import os
print(os.getcwd())
``````

``````json
{ "key": "value" }
``````
"@
    $doc = Import-Markdown -Content $markdown
  }

  Context 'When piped a MarkdigDocument' {
    It 'Should return all fenced code blocks' {
      $blocks = $doc | Select-MarkdownFencedCodeBlock
      @($blocks).Count | Should-Be 3
    }

    It 'Should return FencedCodeBlock types' {
      $blocks = $doc | Select-MarkdownFencedCodeBlock
      $blocks | Should-All { $_ -is [Markdig.Syntax.FencedCodeBlock] }
    }
  }

  Context 'When filtering by -Language' {
    It 'Should return only blocks matching the given language' {
      $blocks = $doc | Select-MarkdownFencedCodeBlock -Language python
      @($blocks).Count | Should-Be 1
      $blocks.Info | Should-Be 'python'
    }

    It 'Should return blocks matching any of several languages' {
      $blocks = $doc | Select-MarkdownFencedCodeBlock -Language powershell, json
      @($blocks).Count | Should-Be 2
    }
  }

  Context 'When using -First' {
    It 'Should return only the first N blocks' {
      $blocks = $doc | Select-MarkdownFencedCodeBlock -First 2
      @($blocks).Count | Should-Be 2
    }
  }

  Context 'When using -Skip' {
    It 'Should skip the first N blocks' {
      $blocks = $doc | Select-MarkdownFencedCodeBlock -Skip 1
      @($blocks).Count | Should-Be 2
    }
  }

  Context 'When passed as argument' {
    It 'Should accept a MarkdigDocument positionally' {
      $blocks = Select-MarkdownFencedCodeBlock $doc
      @($blocks).Count | Should-Be 3
    }
  }

  Context 'When document has no code blocks' {
    BeforeAll {
      $noCodeDoc = Import-Markdown -Content "# Just a heading`n`nParagraph."
    }

    It 'Should return nothing' {
      $blocks = $noCodeDoc | Select-MarkdownFencedCodeBlock
      $blocks | Should-BeNull
    }
  }

  Context 'When using the Select-FencedCodeBlock alias' {
    It 'Should behave the same as Select-MarkdownFencedCodeBlock' {
      $blocks = $doc | Select-FencedCodeBlock
      @($blocks).Count | Should-Be 3
    }
  }
}

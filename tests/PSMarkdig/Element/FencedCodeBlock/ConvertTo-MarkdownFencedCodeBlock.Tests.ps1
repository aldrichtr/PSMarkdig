
Describe 'ConvertTo-MarkdownFencedCodeBlock' -Tags @('unit', 'Element', 'FencedCodeBlock') {
  Context 'When converting code with a language' {
    BeforeAll {
      $block = 'Get-Process' | ConvertTo-MarkdownFencedCodeBlock -Language powershell
    }

    It 'returns a Markdig.Syntax.FencedCodeBlock' {
      $block.GetType().FullName | Should-Be 'Markdig.Syntax.FencedCodeBlock'
    }

    It 'sets the requested language' {
      $block.Info | Should-Be 'powershell'
    }

    It 'round-trips through ConvertFrom-MarkdownFencedCodeBlock' {
      $block | ConvertFrom-MarkdownFencedCodeBlock | Should-Be 'Get-Process'
    }
  }

  Context 'When Language is omitted' {
    It 'has no language' {
      $block = 'print(1)' | ConvertTo-MarkdownFencedCodeBlock
      [string]::IsNullOrEmpty($block.Info) | Should-BeTrue
    }
  }

  Context 'When the resulting block is detached' {
    It 'is not attached to the parsed document' {
      $block = 'x' | ConvertTo-MarkdownFencedCodeBlock
      $block.Parent | Should-BeNull
    }
  }

  Context 'When given a -Document for pipeline/context' {
    It 'can be inserted into that document' {
      $d = Import-Markdown -Content "# Existing`n`nContent."
      $block = 'Get-Service' | ConvertTo-MarkdownFencedCodeBlock -Language powershell -Document $d
      $d.Ast.Insert(0, $block)
      $rendered = Write-MarkdownElement $d
      $rendered | Should-MatchString '```powershell'
      $rendered | Should-MatchString 'Get-Service'
    }
  }

  It 'does not throw on the end banner ($self)' {
    { 'x' | ConvertTo-MarkdownFencedCodeBlock } | Should -Not -Throw
  }
}

Describe 'ConvertTo-MarkdownYamlFrontMatterBlock' -Tags @('unit', 'YamlFrontMatter') {
  Context 'When converting a hashtable' {
    BeforeAll {
      $block = @{ title = 'New Document'; tags = @('alpha', 'beta') } | ConvertTo-MarkdownYamlFrontMatterBlock
    }

    It 'returns a Markdig.Extensions.Yaml.YamlFrontMatterBlock' {
      $block.GetType().FullName | Should-Be 'Markdig.Extensions.Yaml.YamlFrontMatterBlock'
    }

    It 'round-trips through ConvertFrom-MarkdownYamlFrontMatterBlock' {
      $fm = $block | ConvertFrom-MarkdownYamlFrontMatterBlock
      $fm.title | Should-Be 'New Document'
    }

    It 'preserves array values' {
      $fm = $block | ConvertFrom-MarkdownYamlFrontMatterBlock
      $fm.tags | Should-BeCollection @('alpha', 'beta')
    }
  }

  Context 'When given a -Document for line-ending context' {
    It 'uses CRLF line endings matching the document' {
      $crlf = "---`r`ntitle: a`r`n---`r`n`r`n# c`r`n"
      $d = Import-Markdown -Content $crlf
      $block = @{ title = 'b' } | ConvertTo-MarkdownYamlFrontMatterBlock -Document $d
      $null = $d.Ast.RemoveAt(0)
      $d.Ast.Insert(0, $block)
      $rendered = Write-MarkdownElement $d
      ($rendered -split '# c')[0] -match "`r`n" | Should-BeTrue
    }
  }

  It 'does not throw on the end banner ($self)' {
    { @{ title = 'x' } | ConvertTo-MarkdownYamlFrontMatterBlock } | Should -Not -Throw
  }
}

Describe 'Remove-MarkdownYamlFrontMatterBlock' -Tags @('unit', 'YamlFrontMatter') {
  BeforeAll { $md = "---`ntitle: X`n---`n`n# Content`n" }

  Context 'When document has front matter' {
    BeforeAll { $d = Import-Markdown -Content $md; $d | Remove-MarkdownYamlFrontMatterBlock }

    It 'removes the YamlFrontMatterBlock' {
      $d | Select-MarkdownYamlFrontMatterBlock | Should-BeNull
    }

    It 'keeps body content' {
      (Write-MarkdownElement $d) | Should-MatchString '# Content'
    }
  }

  Context 'When document has no front matter' {
    BeforeAll { $d = Import-Markdown -Content "# no fm`n`ntext" }
    It 'is a no-op (does not throw)' {
      { $d | Remove-MarkdownYamlFrontMatterBlock } | Should -Not -Throw
    }
  }

  It 'honors -WhatIf' {
    $d = Import-Markdown -Content $md
    $d | Remove-MarkdownYamlFrontMatterBlock -WhatIf
    $d | Select-MarkdownYamlFrontMatterBlock | Should-NotBeNull
  }
}

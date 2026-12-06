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

    It 'calls MarkModified' { $d.Modified | Should-BeTrue }
  }

  Context 'When document has no front matter' {
    BeforeAll { $d = Import-Markdown -Content "# no fm`n`ntext" }
    It 'is a no-op and does not mark modified' {
      { $d | Remove-MarkdownYamlFrontMatterBlock } | Should -Not -Throw
      $d.Modified | Should-BeFalse
    }
  }

  It 'honors -WhatIf' {
    $d = Import-Markdown -Content $md
    $d | Remove-MarkdownYamlFrontMatterBlock -WhatIf
    $d | Select-MarkdownYamlFrontMatterBlock | Should-NotBeNull
  }
}

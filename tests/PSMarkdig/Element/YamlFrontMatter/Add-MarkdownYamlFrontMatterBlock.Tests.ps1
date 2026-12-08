Describe 'Add-MarkdownYamlFrontMatterBlock' -Tags @('unit', 'YamlFrontMatter') {
  BeforeAll { $md = "# Title`n`nSome text`n" }

  Context 'When document has no front matter' {
    BeforeAll { $d = Import-Markdown -Content $md; $d | Add-MarkdownYamlFrontMatterBlock @{ title = 'New' } }

    It 'inserts front matter at the start of the document' {
      $fm = $d | Select-MarkdownYamlFrontMatterBlock | ConvertFrom-MarkdownYamlFrontMatterBlock
      $fm.title | Should-Be 'New'
    }

    It 'keeps body content' {
      (Write-MarkdownElement $d) | Should-MatchString '# Title'
    }
  }

  Context 'When document already has front matter' {
    It 'throws' {
      $d = Import-Markdown -Content "---`ntitle: Old`n---`n`n# Title`n"
      { $d | Add-MarkdownYamlFrontMatterBlock @{ title = 'New' } } | Should-Throw
    }
  }

  It 'honors -WhatIf' {
    $d = Import-Markdown -Content $md
    $d | Add-MarkdownYamlFrontMatterBlock @{ title = 'Nope' } -WhatIf
    $d | Select-MarkdownYamlFrontMatterBlock | Should-BeNull
  }

  It 'does not throw on the end banner ($self)' {
    $d = Import-Markdown -Content $md
    { $d | Add-MarkdownYamlFrontMatterBlock @{ title = 'New' } } | Should -Not -Throw
  }
}

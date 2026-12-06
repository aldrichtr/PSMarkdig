Describe 'Set-MarkdownYamlFrontMatterBlock' -Tags @('unit', 'YamlFrontMatter') {
  BeforeAll { $md = "---`ntitle: Old`nversion: 1`n---`n`n# Content`n" }

  Context 'When replacing front matter (Set = overwrite)' {
    BeforeAll { $d = Import-Markdown -Content $md; $d | Set-MarkdownYamlFrontMatterBlock @{ title = 'New' } }

    It 'replaces with the given object' {
      $fm = $d | Select-MarkdownYamlFrontMatterBlock | ConvertFrom-MarkdownYamlFrontMatterBlock
      $fm.title | Should-Be 'New'
    }

    It 'does NOT preserve unspecified fields (overwrite, not merge)' {
      $fm = $d | Select-MarkdownYamlFrontMatterBlock | ConvertFrom-MarkdownYamlFrontMatterBlock
      ($fm.PSObject.Properties.Name -notcontains 'version') | Should-BeTrue
    }

    It 'calls MarkModified' { $d.Modified | Should-BeTrue }
  }

  Context 'When document has no front matter' {
    It 'throws' {
      $d = Import-Markdown -Content "# no fm`n`ntext"
      { $d | Set-MarkdownYamlFrontMatterBlock @{ title = 'x' } } | Should-Throw
    }
  }

  It 'honors -WhatIf' {
    $d = Import-Markdown -Content $md
    $d | Set-MarkdownYamlFrontMatterBlock @{ title = 'Nope' } -WhatIf
    ($d | Select-MarkdownYamlFrontMatterBlock | ConvertFrom-MarkdownYamlFrontMatterBlock).title | Should-Be 'Old'
  }

  It 'does not throw on the end banner ($self)' {
    $d = Import-Markdown -Content $md
    { $d | Set-MarkdownYamlFrontMatterBlock @{ title = 'New' } } | Should -Not -Throw
  }
}

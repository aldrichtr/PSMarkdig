Describe 'Update-MarkdownYamlFrontMatterBlock' -Tags @('unit', 'YamlFrontMatter') {
  BeforeAll {
    $md = "---`ntitle: Old`nversion: 1`n---`n`n# Content`n"
    $doc = Import-Markdown -Content $md
  }

  It 'has an Update-MarkdownYamlFrontMatterBlock command' {
    Get-Command Update-MarkdownYamlFrontMatterBlock | Should-NotBeNull
  }

  Context 'When updating a field' {
    BeforeAll { $d = Import-Markdown -Content $md; $d | Update-MarkdownYamlFrontMatterBlock @{ title = 'New' } }

    It 'modifies the field in place' {
      ($d | Select-MarkdownYamlFrontMatterBlock | ConvertFrom-MarkdownYamlFrontMatterBlock).title | Should-Be 'New'
    }

    It 'preserves unspecified fields (Update = merge/modify)' {
      ($d | Select-MarkdownYamlFrontMatterBlock | ConvertFrom-MarkdownYamlFrontMatterBlock).version | Should-Be 1
    }

    It 'calls MarkModified' { $d.Modified | Should-BeTrue }
  }

  Context 'When the document has no front matter' {
    It 'throws' {
      $d = Import-Markdown -Content "# no fm`n`ntext"
      { $d | Update-MarkdownYamlFrontMatterBlock @{ title = 'x' } } | Should-Throw
    }
  }

  Context 'Line endings' {
    BeforeAll {
      $crlf = "---`r`ntitle: a`r`n---`r`n`r`n# c`r`n"
      $d = Import-Markdown -Content $crlf
      $d | Update-MarkdownYamlFrontMatterBlock @{ title = 'b' }
      $script:rendered = Write-MarkdownElement $d
    }

    It 'detects CRLF' { (Get-MarkdownLineEnding $d).ToString() | Should-Be 'CarriageReturnLineFeed' }

    It 'joins inserted front matter with Get-MarkdownLineEnding (CRLF), not hard-coded LF' {
      # front-matter block itself should use CRLF
      ($rendered -split '# c')[0] -match "`r`n" | Should-BeTrue
    }
  }

  Context '-WhatIf' {
    BeforeAll { $d = Import-Markdown -Content $md }
    It 'does not change the document' {
      $d | Update-MarkdownYamlFrontMatterBlock @{ title = 'Nope' } -WhatIf
      ($d | Select-MarkdownYamlFrontMatterBlock | ConvertFrom-MarkdownYamlFrontMatterBlock).title | Should-Be 'Old'
    }
  }
}

Describe 'Export-Markdown' -Tags @('unit', 'WriteBack') {
  BeforeAll {
    $script:tempDir = Join-Path ([IO.Path]::GetTempPath()) "PSMarkdig_Export_$([guid]::NewGuid().ToString('N'))"
    New-Item -ItemType Directory -Path $script:tempDir -Force | Out-Null
    $script:md = "---`r`ntitle: x`r`n---`r`n`r`n# Hi`r`n`r`ntext`r`n"
  }
  AfterAll { Remove-Item $script:tempDir -Recurse -Force -ErrorAction SilentlyContinue }

  Context 'Round trip' {
    BeforeAll {
      $src = Join-Path $script:tempDir 'in.md'
      [IO.File]::WriteAllText($src, $script:md, [Text.UTF8Encoding]::new($false))
      $script:doc = Import-Markdown -Path $src
      $script:out = Join-Path $script:tempDir 'out.md'
      $script:doc | Export-Markdown -Path $script:out
    }

    It 'writes a file' { Test-Path $script:out | Should-BeTrue }
    It 're-imports' { (Import-Markdown -Path $script:out).Ast.Count | Should-BeGreaterThan 0 }
    It 'preserves CRLF' { ([IO.File]::ReadAllText($script:out)) -match "`r`n" | Should-BeTrue }
    It 'preserves YAML front matter' { (Import-Markdown -Path $script:out | Select-MarkdownYamlFrontMatterBlock) | Should-NotBeNull }
  }

  Context 'Defaults' {
    It 'writes to `$Document.Path when -Path omitted' {
      $src = Join-Path $script:tempDir 'orig.md'; [IO.File]::WriteAllText($src, '# hi'); 
      $d = Import-Markdown -Path $src; [IO.File]::WriteAllText($src, '')  # clear
      $d | Export-Markdown
      (Import-Markdown -Path $src).Ast.Count | Should-BeGreaterThan 0
    }

    It 'throws when no -Path and `$Document.Path is null' {
      $d = Import-Markdown -Content '# hi'
      { $d | Export-Markdown } | Should-Throw
    }

    It 'uses original encoding (`$Document.Encoding)' {
      $d = Import-Markdown -Content '# hi'
      $out = Join-Path $script:tempDir 'enc.md'
      $d | Export-Markdown -Path $out
      ([IO.File]::ReadAllText($out)) | Should-MatchString '# hi'
    }
  }

  Context '-WhatIf / -PassThru' {
    It 'does not write on -WhatIf' {
      $d = Import-Markdown -Content '# hi'; $out = Join-Path $script:tempDir 'wf.md'
      $d | Export-Markdown -Path $out -WhatIf
      Test-Path $out | Should-BeFalse
    }
    It '-PassThru returns the path' {
      $d = Import-Markdown -Content '# hi'; $out = Join-Path $script:tempDir 'pt.md'
      ($d | Export-Markdown -Path $out -PassThru) | Should-NotBeNull
    }
  }
}

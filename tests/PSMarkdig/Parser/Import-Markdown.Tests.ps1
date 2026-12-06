
Describe 'Import-Markdown' -Tags @('unit', 'MarkdigObject') {
  BeforeAll {
    # Create a temp markdown file with known encoding and content
    $tempDir = Join-Path ([System.IO.Path]::GetTempPath()) "PSMarkdig_Tests_$([guid]::NewGuid().ToString('N'))"
    New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

    $utf8Content = @"
---
title: UTF8 Test
---

# Hello World

Paragraph text.
"@
    $utf8Path = Join-Path $tempDir 'utf8.md'
    [System.IO.File]::WriteAllText($utf8Path, $utf8Content, [System.Text.UTF8Encoding]::new($false))

    $utf8BomPath = Join-Path $tempDir 'utf8bom.md'
    [System.IO.File]::WriteAllText($utf8BomPath, $utf8Content, [System.Text.UTF8Encoding]::new($true))

    $crlfContent = "# Title`r`n`r`nParagraph`r`n"
    $crlfPath = Join-Path $tempDir 'crlf.md'
    [System.IO.File]::WriteAllText($crlfPath, $crlfContent, [System.Text.UTF8Encoding]::new($false))

    $lfContent = "# Title`n`nParagraph`n"
    $lfPath = Join-Path $tempDir 'lf.md'
    [System.IO.File]::WriteAllText($lfPath, $lfContent, [System.Text.UTF8Encoding]::new($false))
  }

  AfterAll {
    Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue
  }

  Context 'When importing from a file path' {
    BeforeAll {
      $result = Import-Markdown -Path $utf8Path
    }

    It 'Should return a MarkdigDocument' {
      $result | Should-HaveType ([MarkdigDocument])
    }

    It 'Should populate the Path property' {
      $result.Path | Should-NotBeEmptyString
    }

    It 'Should resolve to the full path' {
      $result.Path | Should-BeString $utf8Path
    }

    It 'Should detect UTF-8 encoding (no BOM)' {
      $result.Encoding.GetPreamble().Length | Should-Be 0
    }

    It 'Should have parsed the AST' {
      $result.Ast.Count | Should-BeGreaterThan 0
    }
  }

  Context 'When importing a UTF-8 BOM file' {
    BeforeAll {
      $result = Import-Markdown -Path $utf8BomPath
    }

    It 'Should detect UTF-8 BOM encoding' {
      $result.Encoding.GetPreamble().Length | Should-BeGreaterThan 0
    }
  }

  Context 'When detecting line endings' {
    It 'Should detect CRLF' {
      $result = Import-Markdown -Path $crlfPath
      (Get-MarkdownLineEnding $result).ToString() | Should-Be ([Markdig.Helpers.Newline]::CarriageReturnLineFeed).ToString()
    }

    It 'Should detect LF' {
      $result = Import-Markdown -Path $lfPath
      (Get-MarkdownLineEnding $result).ToString() | Should-Be ([Markdig.Helpers.Newline]::LineFeed).ToString()
    }
  }

  Context 'When importing from pipeline text' {
    BeforeAll {
      $markdown = "# Test`n`nContent here"
      $result = $markdown | Import-Markdown
    }

    It 'Should return a MarkdigDocument' {
      $result | Should-HaveType ([MarkdigDocument])
    }

    It 'Should have no source path' {
      $result.Path | Should-BeNull
    }

    It 'Should parse the content' {
      $result.Ast.Count | Should-BeGreaterThan 0
    }
  }

  Context 'When importing from Get-ChildItem (PSPath binding)' {
    BeforeAll {
      $result = Get-ChildItem $utf8Path | Import-Markdown
    }

    It 'Should return a MarkdigDocument' {
      $result | Should-HaveType ([MarkdigDocument])
    }

    It 'Should have the file path set' {
      $result.Path | Should-NotBeEmptyString
    }
  }

  Context 'Pipeline unrolling - the core scenario' {
    It 'Should pipe directly to Select-MarkdownYamlFrontMatterBlock + ConvertFrom without the comma trick' {
      $doc = Import-Markdown -Path $utf8Path
      $fm = $doc | Select-MarkdownYamlFrontMatterBlock | ConvertFrom-MarkdownYamlFrontMatterBlock
      $fm | Should-NotBeNull
      $fm.title | Should-Be 'UTF8 Test'
    }

    It 'Should pipe directly to Select-MarkdigDescendant' {
      $doc = Import-Markdown -Path $utf8Path
      $descendants = $doc | Select-MarkdigDescendant
      $descendants | Should-NotBeNull
    }
  }

  Context 'Error handling' {
    It 'Should throw for a non-existent file' {
      { Import-Markdown -Path 'C:\nonexistent\fake.md' } | Should-Throw
    }
  }
}

Context 'When -Content is an array (AddRange)' {
  BeforeAll { $arr = Import-Markdown -Content @('# h','','text') }

  It 'does not collapse the array into one element; blank line preserved' {
    (Write-MarkdownElement $arr) | Should-MatchString '# h\s+text'
  }

  It 'matches the string form' {
    $str = Import-Markdown -Content "# h`n`ntext"
    (Write-MarkdownElement $arr).Trim() | Should-Be (Write-MarkdownElement $str).Trim()
  }

  It 'matches piped form' {
    $piped = @('# h','','text') | Import-Markdown
    (Write-MarkdownElement $arr).Trim() | Should-Be (Write-MarkdownElement $piped).Trim()
  }
}

Context 'Encoding (P1-2)' {
  It 'detects UTF-16 and uses it to read (not just stores it)' {
    $dir = Join-Path ([IO.Path]::GetTempPath()) "psm_enc_$([guid]::NewGuid().ToString('N'))"; New-Item -ItemType Directory $dir -Force | Out-Null
    $u16 = Join-Path $dir 'u16.md'
    [IO.File]::WriteAllText($u16, "# Hello`n`nworld", [System.Text.Encoding]::Unicode)
    $r = Import-Markdown -Path $u16
    $r.Encoding.WebName | Should-Be 'utf-16'
    $r.Ast.Count | Should-BeGreaterThan 0
    (Write-MarkdownElement $r) | Should-MatchString 'Hello'
    Remove-Item $dir -Recurse -Force
  }

  It 'reads with detected encoding; multi-file does not reuse previous file encoding' {
    $dir = Join-Path ([IO.Path]::GetTempPath()) "psm_enc_$([guid]::NewGuid().ToString('N'))"; New-Item -ItemType Directory $dir -Force | Out-Null
    $u16 = Join-Path $dir 'a.md'; [IO.File]::WriteAllText($u16, "# Alpha`n`nx", [System.Text.Encoding]::Unicode)   # UTF-16 LE BOM
    $u8  = Join-Path $dir 'b.md'; [IO.File]::WriteAllText($u8, "# Bravo`n`ny", [System.Text.UTF8Encoding]::new($false))  # plain UTF-8
    $r = Import-Markdown -Path $u16, $u8
    @($r).Count | Should-Be 2
    $r[0].Encoding.WebName | Should-Be 'utf-16'
    (Write-MarkdownElement $r[0]) | Should-MatchString 'Alpha'
    $r[1].Encoding.WebName | Should-NotBe 'utf-16'        # not carried over from previous file; reset per file
    $r[1].Encoding.WebName | Should-MatchString 'utf-8|us-ascii'
    (Write-MarkdownElement $r[1]) | Should-MatchString 'Bravo'
    Remove-Item $dir -Recurse -Force
  }
}

Describe 'Write-MarkdownElement' -Tags @('unit') {
  BeforeAll {
    $markdown = @"
---
title: Roundtrip Test
---

# Heading

Paragraph with **bold** and *italic*.

- List item 1
- List item 2
"@
    $doc = Import-Markdown -Content $markdown
  }

  Context 'When rendering a full MarkdigDocument' {
    BeforeAll {
      $output = $doc | Write-MarkdownElement
    }

    It 'Should return a string' {
      $output | Should-HaveType ([string])
    }

    It 'Should contain the heading' {
      $output | Should-MatchString '# Heading'
    }

    It 'Should contain the front matter delimiters' {
      $output | Should-MatchString '^---'
    }

    It 'Should contain bold markup' {
      $output | Should-MatchString '\*\*bold\*\*'
    }
  }

  Context 'When rendering individual AST elements' {
    It 'Should render a single heading block' {
      $heading = $doc | Select-MarkdigDescendant -Type 'HeadingBlock' | Select-Object -First 1
      $output = Write-MarkdownElement -Element $heading
      $output | Should-NotBeEmptyString
      $output | Should-MatchString 'Heading'
    }
  }

  Context 'Roundtrip fidelity' {
    It 'Should preserve content through parse-then-render' {
      $simpleMarkdown = "# Simple`n`nParagraph.`n"
      $doc2 = Import-Markdown -Content $simpleMarkdown
      $rendered = $doc2 | Write-MarkdownElement
      # Roundtrip should preserve the structure (may have minor whitespace differences)
      $rendered | Should-MatchString '# Simple'
      $rendered | Should-MatchString 'Paragraph\.'
    }

    It 'Should preserve a fenced code block info string and content' {
      $codeMarkdown = "# Title`n`n``````powershell`nGet-Process`n``````"
      $doc3 = Import-Markdown -Content $codeMarkdown
      $rendered = $doc3 | Write-MarkdownElement
      $rendered | Should-MatchString '```powershell'
      $rendered | Should-MatchString 'Get-Process'
    }
  }

  Context 'Backward compatibility' {
    It 'Should accept a raw MarkdownObject' {
      $output = Write-MarkdownElement -Element $doc.Ast
      $output | Should-HaveType ([string])
      $output | Should-NotBeEmptyString
    }
  }

  Context 'SmartyPants round-trip (MarkdigSmartyPantRoundtripRenderer)' {
    It 'Should preserve a 2-dash sequence' {
      $out = Import-Markdown -Content 'A -- B.' | Write-MarkdownElement
      $out | Should-MatchString 'A -- B\.'
    }

    It 'Should preserve a 3-dash sequence' {
      $out = Import-Markdown -Content 'A --- B.' | Write-MarkdownElement
      $out | Should-MatchString 'A --- B\.'
    }

    It 'Should preserve an ellipsis' {
      $out = Import-Markdown -Content 'Wait...' | Write-MarkdownElement
      $out | Should-MatchString 'Wait\.\.\.'
    }

    It 'Should preserve quoted text' {
      $out = Import-Markdown -Content 'A "quoted" word.' | Write-MarkdownElement
      $out | Should-MatchString 'A "quoted" word\.'
    }

    It 'Should preserve a pipe-table header separator' {
      $table = "| A | B |`n| --- | --- |`n| 1 | 2 |`n"
      $out = Import-Markdown -Content $table | Write-MarkdownElement
      $out | Should-MatchString '\| --- \| --- \|'
    }
  }

  Context 'EmojiAndSmiley round-trip (ASCII smileys/arrows disabled)' {
    It 'Should not rewrite an ASCII arrow to a Unicode glyph' {
      $out = Import-Markdown -Content 'A -> B.' | Write-MarkdownElement
      $out | Should-MatchString 'A -> B\.'
    }

    It 'Should not rewrite an ASCII smiley to a Unicode glyph' {
      $out = Import-Markdown -Content 'Hi :) there.' | Write-MarkdownElement
      $out | Should-MatchString 'Hi :\) there\.'
    }
  }
}
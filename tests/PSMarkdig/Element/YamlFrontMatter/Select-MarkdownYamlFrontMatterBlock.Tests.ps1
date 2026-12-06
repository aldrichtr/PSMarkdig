Describe 'Select-MarkdownYamlFrontMatterBlock' -Tags @('unit') {
  BeforeAll {
    $markdownWithFm = @"
---
title: My Document
author: Tim Aldrich
tags:
  - powershell
  - markdig
---

# Content

Body text here.
"@
    $markdownWithoutFm = @"
# No Front Matter

Just a regular document.
"@
    $docWithFm = Import-Markdown -Content $markdownWithFm
    $docWithoutFm = Import-Markdown -Content $markdownWithoutFm
  }

  Context 'Select returns a raw Markdig object; ConvertFrom converts' {
    It 'Should return front matter when piped a MarkdigDocument' {
      $fm = $docWithFm | Select-MarkdownYamlFrontMatterBlock
      $fm | Should-NotBeNull
    }

    It 'Should return a Markdig.Extensions.Yaml.YamlFrontMatterBlock (not a converted object)' {
      $fm = $docWithFm | Select-MarkdownYamlFrontMatterBlock
      $fm.GetType().FullName | Should-Be 'Markdig.Extensions.Yaml.YamlFrontMatterBlock'
    }

    It 'Should return front matter when passed as argument' {
      $fm = Select-MarkdownYamlFrontMatterBlock $docWithFm
      $fm | Should-NotBeNull
    }

    It 'Should parse the title field (via ConvertFrom-MarkdownYamlFrontMatterBlock)' {
      $fm = $docWithFm | Select-MarkdownYamlFrontMatterBlock | ConvertFrom-MarkdownYamlFrontMatterBlock
      $fm.title | Should-Be 'My Document'
    }

    It 'Should parse the author field (via ConvertFrom-MarkdownYamlFrontMatterBlock)' {
      $fm = $docWithFm | Select-MarkdownYamlFrontMatterBlock | ConvertFrom-MarkdownYamlFrontMatterBlock
      $fm.author | Should-Be 'Tim Aldrich'
    }

    It 'Should parse array fields (via ConvertFrom-MarkdownYamlFrontMatterBlock)' {
      $fm = $docWithFm | Select-MarkdownYamlFrontMatterBlock | ConvertFrom-MarkdownYamlFrontMatterBlock
      $fm.tags | Should-BeCollection @('powershell', 'markdig')
    }

    It 'Should have PSTypeName PSMarkdig.YamlFrontMatter (from ConvertFrom-MarkdownYamlFrontMatterBlock)' {
      $fm = $docWithFm | Select-MarkdownYamlFrontMatterBlock | ConvertFrom-MarkdownYamlFrontMatterBlock
      $fm.PSTypeNames | Should-Any { $_ -eq 'PSMarkdig.YamlFrontMatter' }
    }
  }

  Context 'When document has no front matter' {
    It 'Should return null' {
      $fm = $docWithoutFm | Select-MarkdownYamlFrontMatterBlock
      $fm | Should-BeNull
    }
  }

  Context 'Backward compatibility with raw MarkdownDocument' {
    It 'Should accept a raw MarkdownDocument as argument' {
      $fm = Select-MarkdownYamlFrontMatterBlock $docWithFm.Ast | ConvertFrom-MarkdownYamlFrontMatterBlock
      $fm | Should-NotBeNull
      $fm.title | Should-Be 'My Document'
    }
  }
}
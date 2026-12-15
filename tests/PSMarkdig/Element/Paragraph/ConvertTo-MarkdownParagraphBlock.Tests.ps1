
Describe 'ConvertTo-MarkdownParagraphBlock' -Tags @('unit', 'Paragraph') {
  Context 'When converting plain text' {
    BeforeAll {
      $paragraph = 'New paragraph text.' | ConvertTo-MarkdownParagraphBlock
    }

    It 'returns a Markdig.Syntax.ParagraphBlock' {
      $paragraph.GetType().FullName | Should-Be 'Markdig.Syntax.ParagraphBlock'
    }

    It 'round-trips through ConvertFrom-MarkdownParagraphBlock' {
      $paragraph | ConvertFrom-MarkdownParagraphBlock | Should-Be 'New paragraph text.'
    }
  }

  Context 'When the resulting block is detached' {
    It 'is not attached to the parsed document' {
      $paragraph = 'Detached.' | ConvertTo-MarkdownParagraphBlock
      $paragraph.Parent | Should-BeNull
    }
  }

  Context 'When given a -Document for pipeline/context' {
    It 'can be inserted into that document' {
      $d = Import-Markdown -Content "# Existing`n`nContent."
      $paragraph = 'Inserted paragraph.' | ConvertTo-MarkdownParagraphBlock -Document $d
      $d.Ast.Add($paragraph)
      $rendered = Write-MarkdownElement $d
      $rendered | Should-MatchString 'Inserted paragraph.'
    }
  }

  It 'does not throw on the end banner ($self)' {
    { 'x' | ConvertTo-MarkdownParagraphBlock } | Should -Not -Throw
  }
}

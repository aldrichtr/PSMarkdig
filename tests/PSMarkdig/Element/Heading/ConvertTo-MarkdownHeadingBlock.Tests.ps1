
Describe 'ConvertTo-MarkdownHeadingBlock' -Tags @('unit', 'Heading') {
  Context 'When converting plain text' {
    BeforeAll {
      $heading = 'New Section' | ConvertTo-MarkdownHeadingBlock -Level 2
    }

    It 'returns a Markdig.Syntax.HeadingBlock' {
      $heading.GetType().FullName | Should-Be 'Markdig.Syntax.HeadingBlock'
    }

    It 'sets the requested level' {
      $heading.Level | Should-Be 2
    }

    It 'round-trips through ConvertFrom-MarkdownHeadingBlock' {
      $heading | ConvertFrom-MarkdownHeadingBlock | Should-Be 'New Section'
    }
  }

  Context 'When Level is omitted' {
    It 'defaults to level 1' {
      $heading = 'Title' | ConvertTo-MarkdownHeadingBlock
      $heading.Level | Should-Be 1
    }
  }

  Context 'When the resulting block is detached' {
    It 'is not attached to the parsed document' {
      $heading = 'Detached' | ConvertTo-MarkdownHeadingBlock
      $heading.Parent | Should-BeNull
    }
  }

  Context 'When given a -Document for pipeline/context' {
    It 'can be inserted into that document' {
      $d = Import-Markdown -Content "# Existing`n`nContent."
      $heading = 'Inserted' | ConvertTo-MarkdownHeadingBlock -Level 3 -Document $d
      $d.Ast.Insert(0, $heading)
      $rendered = Write-MarkdownElement $d
      $rendered | Should-MatchString '### Inserted'
    }
  }

  It 'does not throw on the end banner ($self)' {
    { 'x' | ConvertTo-MarkdownHeadingBlock } | Should -Not -Throw
  }
}

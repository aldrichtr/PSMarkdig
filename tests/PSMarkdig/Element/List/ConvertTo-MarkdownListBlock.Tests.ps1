
Describe 'ConvertTo-MarkdownListBlock' -Tags @('unit') {
  Context 'When converting plain item text' {
    BeforeAll {
      $wrapped = ConvertTo-MarkdownListBlock -Items 'First', 'Second', 'Third'
    }

    It 'returns a MarkdigElement wrapping a Markdig.Syntax.ListBlock' {
      Should-HaveType -Actual $wrapped -Expected ([MarkdigElement])
      Should-HaveType -Actual $wrapped.Element -Expected ([Markdig.Syntax.ListBlock])
    }

    It 'is unordered by default' {
      $wrapped.Element.IsOrdered | Should-BeFalse
    }

    It 'has one ListItemBlock per item' {
      $wrapped.Element.Count | Should-Be 3
    }

    It 'round-trips through ConvertFrom-MarkdownListBlock' {
      $result = ConvertFrom-MarkdownListBlock -List $wrapped
      $result.Items[0] | Should-MatchString 'First'
      $result.Items[1] | Should-MatchString 'Second'
      $result.Items[2] | Should-MatchString 'Third'
    }
  }

  Context 'When -Ordered is given' {
    BeforeAll {
      $wrapped = ConvertTo-MarkdownListBlock -Items 'Alpha', 'Beta' -Ordered -StartNumber 3
    }

    It 'is ordered' {
      $wrapped.Element.IsOrdered | Should-BeTrue
    }

    It 'starts numbering at the given start number' {
      $wrapped.Element.OrderedStart | Should-Be '3'
    }
  }

  Context 'When a bullet type is given' {
    It 'uses the given bullet character' {
      $wrapped = ConvertTo-MarkdownListBlock -Items 'Item' -BulletType '*'
      $wrapped.Element.BulletType | Should-Be '*'
    }
  }

  Context 'When the resulting block is detached' {
    It 'is not attached to the parsed document' {
      $wrapped = ConvertTo-MarkdownListBlock -Items 'Detached'
      $wrapped.Element.Parent | Should-BeNull
    }

    It 'has a $null Document (ADR-0015)' {
      $wrapped = ConvertTo-MarkdownListBlock -Items 'Detached'
      $wrapped.Document | Should-BeNull
    }
  }

  Context 'When given a -Document for pipeline/context' {
    It 'can be inserted into that document' {
      $d = Import-Markdown -Content "# Existing`n`nContent."
      $wrapped = ConvertTo-MarkdownListBlock -Items 'Inserted' -Document $d
      $d.Ast.Insert(0, $wrapped.Element)
      $rendered = Write-MarkdownElement $d
      $rendered | Should-MatchString 'Inserted'
    }
  }

  It 'does not throw on the end banner ($self)' {
    { ConvertTo-MarkdownListBlock -Items 'x' } | Should -Not -Throw
  }
}

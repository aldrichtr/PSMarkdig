
Describe 'ConvertTo-MarkdownListBlock' -Tags @('unit') {
  Context 'When converting plain item text' {
    BeforeAll {
      $list = ConvertTo-MarkdownListBlock -Items 'First', 'Second', 'Third'
    }

    It 'returns a Markdig.Syntax.ListBlock' {
      Should-HaveType -Actual $list -Expected ([Markdig.Syntax.ListBlock])
    }

    It 'is unordered by default' {
      $list.IsOrdered | Should-BeFalse
    }

    It 'has one ListItemBlock per item' {
      $list.Count | Should-Be 3
    }

    It 'round-trips through ConvertFrom-MarkdownListBlock' {
      $result = ConvertFrom-MarkdownListBlock -List $list
      $result.Items[0] | Should-MatchString 'First'
      $result.Items[1] | Should-MatchString 'Second'
      $result.Items[2] | Should-MatchString 'Third'
    }
  }

  Context 'When -Ordered is given' {
    BeforeAll {
      $list = ConvertTo-MarkdownListBlock -Items 'Alpha', 'Beta' -Ordered -StartNumber 3
    }

    It 'is ordered' {
      $list.IsOrdered | Should-BeTrue
    }

    It 'starts numbering at the given start number' {
      $list.OrderedStart | Should-Be '3'
    }
  }

  Context 'When a bullet type is given' {
    It 'uses the given bullet character' {
      $list = ConvertTo-MarkdownListBlock -Items 'Item' -BulletType '*'
      $list.BulletType | Should-Be '*'
    }
  }

  Context 'When the resulting block is detached' {
    It 'is not attached to the parsed document' {
      $list = ConvertTo-MarkdownListBlock -Items 'Detached'
      $list.Parent | Should-BeNull
    }
  }

  Context 'When given a -Document for pipeline/context' {
    It 'can be inserted into that document' {
      $d = Import-Markdown -Content "# Existing`n`nContent."
      $list = ConvertTo-MarkdownListBlock -Items 'Inserted' -Document $d
      $d.Ast.Insert(0, $list)
      $rendered = Write-MarkdownElement $d
      $rendered | Should-MatchString 'Inserted'
    }
  }

  It 'does not throw on the end banner ($self)' {
    { ConvertTo-MarkdownListBlock -Items 'x' } | Should -Not -Throw
  }
}

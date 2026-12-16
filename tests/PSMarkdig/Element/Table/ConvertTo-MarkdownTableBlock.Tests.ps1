
Describe 'ConvertTo-MarkdownTableBlock' -Tags @('unit') {
  Context 'When building a table from headers and rows' {
    It 'Should return a detached MarkdigElement wrapping a Table' {
      $result = ConvertTo-MarkdownTableBlock -Headers 'Name', 'Age' -Rows @(, @('Alice', '30'))

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Extensions.Tables.Table])
      $result.Document | Should-BeNull
    }

    It 'Should render the headers and rows correctly' {
      $result = ConvertTo-MarkdownTableBlock -Headers 'Name', 'Age' -Rows @(, @('Alice', '30'))
      $rendered = Write-MarkdownElement -Element $result.Element

      $rendered | Should-MatchString '\| Name \| Age \|'
      $rendered | Should-MatchString '\| Alice \| 30 \|'
    }
  }

  Context 'When specifying alignment' {
    It 'Should render the alignment markers in the separator row' {
      $result = ConvertTo-MarkdownTableBlock -Headers 'A', 'B' -Alignment 'Left', 'Right'
      $rendered = Write-MarkdownElement -Element $result.Element

      $rendered | Should-MatchString '\| :--- \| ---: \|'
    }
  }

  Context 'When only headers are given' {
    It 'Should build a header-only table' {
      $result = ConvertTo-MarkdownTableBlock -Headers 'A', 'B'
      $result.Element.Count | Should-Be 1
    }
  }

  Context 'When -Document is given' {
    It 'Should use the document''s line ending and still be detached' {
      $doc = Import-Markdown -Content '# Heading'
      $result = ConvertTo-MarkdownTableBlock -Headers 'A' -Rows @(, @('1')) -Document $doc

      $result.Document | Should-BeNull
      $result.Element.Parent | Should-BeNull
    }
  }

  Context 'When adding the detached table to a document' {
    It 'Should be insertable via Add-MarkdownTableBlock-style direct Ast manipulation' {
      $doc = Import-Markdown -Content '# Heading'
      $result = ConvertTo-MarkdownTableBlock -Headers 'A' -Rows @(, @('1'))
      $doc.Ast.Add($result.Element)

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| A \|'
      $rendered | Should-MatchString '\| 1 \|'
    }
  }
}

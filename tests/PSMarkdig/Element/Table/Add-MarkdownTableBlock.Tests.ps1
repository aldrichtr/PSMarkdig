
Describe 'Add-MarkdownTableBlock' -Tags @('unit') {
  Context 'When appending a table to a document' {
    It 'Should add the new table at the end and render correctly' {
      $doc = Import-Markdown -Content '# Heading'
      Add-MarkdownTableBlock -Document $doc -Headers 'Name', 'Age' -Rows @(, @('Alice', '30')) -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| Name \| Age \|'
      $rendered | Should-MatchString '\| Alice \| 30 \|'
    }

    It 'Should return a MarkdigElement wrapping a Table when -PassThru is given' {
      $doc = Import-Markdown -Content '# Heading'
      $result = Add-MarkdownTableBlock -Document $doc -Headers 'A' -Rows @(, @('1')) -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Extensions.Tables.Table])
    }
  }

  Context 'When inserting at a specific position' {
    It 'Should insert the table at the given index' {
      $doc = Import-Markdown -Content '# Heading'
      Add-MarkdownTableBlock -Document $doc -Headers 'X' -Rows @(, @('y')) -Position 0 -Confirm:$false

      Should-HaveType -Actual $doc.Ast[0] -Expected ([Markdig.Extensions.Tables.Table])
    }
  }

  Context 'When specifying column alignment' {
    It 'Should render the alignment markers in the separator row' {
      $doc = Import-Markdown -Content '# Heading'
      Add-MarkdownTableBlock -Document $doc -Headers 'A', 'B', 'C' -Rows @(, @('1', '2', '3')) -Alignment 'Left', 'Center', 'Right' -Confirm:$false

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| :--- \| :---: \| ---: \|'
    }
  }

  Context 'When -WhatIf is given' {
    It 'Should not modify the document' {
      $doc = Import-Markdown -Content '# Heading'
      Add-MarkdownTableBlock -Document $doc -Headers 'A' -Rows @(, @('1')) -WhatIf

      $doc | Select-MarkdownTableBlock | Should-BeNull
    }
  }
}


Describe 'ConvertTo-MarkdownTableCellBlock' -Tags @('unit') {
  Context 'When building a cell from text' {
    It 'Should return a detached MarkdigElement wrapping a TableCell' {
      $result = ConvertTo-MarkdownTableCellBlock -Text 'Alice'

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Extensions.Tables.TableCell])
      $result.Document | Should-BeNull
      $result.Element.Parent | Should-BeNull
    }

    It 'Should default ColumnSpan/RowSpan to 1' {
      $result = ConvertTo-MarkdownTableCellBlock -Text 'Alice'
      $result.Element.ColumnSpan | Should-Be 1
      $result.Element.RowSpan | Should-Be 1
    }
  }

  Context 'When -ColumnSpan/-RowSpan are given' {
    It 'Should set them on the new cell' {
      $result = ConvertTo-MarkdownTableCellBlock -Text 'Alice' -ColumnSpan 2 -RowSpan 3
      $result.Element.ColumnSpan | Should-Be 2
      $result.Element.RowSpan | Should-Be 3
    }
  }

  Context 'When adding the detached cell to an existing row' {
    It 'Should render correctly once inserted' {
      $doc = Import-Markdown -Content "| A | B |`n| --- | --- |`n| 1 | 2 |"
      $row = $doc | Select-MarkdownTableRowBlock -DataRow
      $newCell = ConvertTo-MarkdownTableCellBlock -Text 'X'
      $row.Element.Add($newCell.Element)

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| 1 \| 2 \| X \|'
    }
  }
}

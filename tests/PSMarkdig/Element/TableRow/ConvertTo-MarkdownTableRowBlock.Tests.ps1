
Describe 'ConvertTo-MarkdownTableRowBlock' -Tags @('unit') {
  Context 'When building a row from cell text' {
    It 'Should return a detached MarkdigElement wrapping a TableRow' {
      $result = ConvertTo-MarkdownTableRowBlock -Cells 'Alice', '30'

      Should-HaveType -Actual $result -Expected ([MarkdigElement])
      Should-HaveType -Actual $result.Element -Expected ([Markdig.Extensions.Tables.TableRow])
      $result.Document | Should-BeNull
      $result.Element.Parent | Should-BeNull
    }

    It 'Should default IsHeader to $false' {
      $result = ConvertTo-MarkdownTableRowBlock -Cells 'A'
      $result.Element.IsHeader | Should-BeFalse
    }
  }

  Context 'When -Header is given' {
    It 'Should set IsHeader to $true' {
      $result = ConvertTo-MarkdownTableRowBlock -Cells 'Name', 'Age' -Header
      $result.Element.IsHeader | Should-BeTrue
    }
  }

  Context 'When adding the detached row to an existing table' {
    It 'Should render correctly once inserted' {
      $doc = Import-Markdown -Content "| A | B |`n| --- | --- |`n| 1 | 2 |"
      $table = $doc | Select-MarkdownTableBlock
      $newRow = ConvertTo-MarkdownTableRowBlock -Cells 'X', 'Y'
      $table.Element.Add($newRow.Element)

      $rendered = $doc | Write-MarkdownElement
      $rendered | Should-MatchString '\| X \| Y \|'
    }
  }
}


Describe 'ConvertFrom-MarkdownTableBlock' -Tags @('unit') {
  Context 'When converting a simple table' {
    It 'Should return the headers and rows' {
      $doc = Import-Markdown -Content "| A | B |`n| --- | --- |`n| 1 | 2 |`n| 3 | 4 |"
      $table = $doc | Select-MarkdownTableBlock
      $info = $table | ConvertFrom-MarkdownTableBlock

      ($info.Headers -join ',') | Should-Be 'A,B'
      $info.Rows.Count | Should-Be 2
      ($info.Rows[0] -join ',') | Should-Be '1,2'
      ($info.Rows[1] -join ',') | Should-Be '3,4'
    }

    It 'Should return a PSCustomObject by default' {
      $doc = Import-Markdown -Content "| A |`n| --- |`n| 1 |"
      $table = $doc | Select-MarkdownTableBlock
      $info = $table | ConvertFrom-MarkdownTableBlock
      Should-HaveType -Actual $info -Expected ([PSCustomObject])
    }

    It 'Should return a hashtable for -AsHashtable' {
      $doc = Import-Markdown -Content "| A |`n| --- |`n| 1 |"
      $table = $doc | Select-MarkdownTableBlock
      $info = $table | ConvertFrom-MarkdownTableBlock -AsHashtable
      Should-HaveType -Actual $info -Expected ([hashtable])
    }
  }

  Context 'When converting alignment' {
    It 'Should return the alignment for each column' {
      $doc = Import-Markdown -Content "| A | B | C |`n| :--- | :---: | ---: |`n| 1 | 2 | 3 |"
      $table = $doc | Select-MarkdownTableBlock
      $info = $table | ConvertFrom-MarkdownTableBlock

      $info.Alignment[0] | Should-Be 'Left'
      $info.Alignment[1] | Should-Be 'Center'
      $info.Alignment[2] | Should-Be 'Right'
    }

    It 'Should return $null for a column with no explicit alignment' {
      $doc = Import-Markdown -Content "| A |`n| --- |`n| 1 |"
      $table = $doc | Select-MarkdownTableBlock
      $info = $table | ConvertFrom-MarkdownTableBlock
      $info.Alignment[0] | Should-BeNull
    }
  }

  Context 'When a cell contains a link' {
    It 'Should recreate the link markdown by default' {
      $doc = Import-Markdown -Content "| A |`n| --- |`n| [text](http://example.com) |"
      $table = $doc | Select-MarkdownTableBlock
      $info = $table | ConvertFrom-MarkdownTableBlock
      $info.Rows[0][0] | Should-Be '[text](http://example.com)'
    }

    It 'Should return the link text only for -NoLink' {
      $doc = Import-Markdown -Content "| A |`n| --- |`n| [text](http://example.com) |"
      $table = $doc | Select-MarkdownTableBlock
      $info = $table | ConvertFrom-MarkdownTableBlock -NoLink
      $info.Rows[0][0] | Should-Be 'text'
    }
  }

  Context 'When the table has only a header row' {
    It 'Should return an empty Rows array' {
      $doc = Import-Markdown -Content "| A | B |`n| --- | --- |"
      $table = $doc | Select-MarkdownTableBlock
      $info = $table | ConvertFrom-MarkdownTableBlock
      @($info.Rows).Count | Should-Be 0
    }
  }
}

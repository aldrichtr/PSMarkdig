
Describe 'ConvertFrom-MarkdownHtmlAttribute' -Tags @('unit') {
  BeforeAll {
    $doc = Import-Markdown -Content '# Heading {#my-id .cls1 .cls2 key1=val1 key2=val2}'
    $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
    $attrs = Select-MarkdownHtmlAttribute -Element $heading
  }

  Context 'Default output' {
    It 'Should return a PSCustomObject with Id/Classes/Properties' {
      $result = $attrs | ConvertFrom-MarkdownHtmlAttribute

      Should-HaveType -Actual $result -Expected ([pscustomobject])
      $result.Id | Should-Be 'my-id'
      @($result.Classes) | Should-BeCollection @('cls1', 'cls2')
      $result.Properties['key1'] | Should-Be 'val1'
      $result.Properties['key2'] | Should-Be 'val2'
    }
  }

  Context '-AsHashtable' {
    It 'Should return a hashtable' {
      $result = $attrs | ConvertFrom-MarkdownHtmlAttribute -AsHashtable

      Should-HaveType -Actual $result -Expected ([hashtable])
      $result.Id | Should-Be 'my-id'
    }
  }

  Context '-Ordered' {
    It 'Should return an ordered dictionary' {
      $result = $attrs | ConvertFrom-MarkdownHtmlAttribute -Ordered

      Should-HaveType -Actual $result -Expected ([System.Collections.Specialized.OrderedDictionary])
      $result.Id | Should-Be 'my-id'
    }
  }

  Context 'When the attributes have no id or classes' {
    It 'Should return empty/null fields without throwing' {
      $plainDoc = Import-Markdown -Content 'Plain paragraph.'
      $paragraph = $plainDoc | Select-MarkdigDescendant -Type 'Markdig.Syntax.ParagraphBlock' | Select-Object -First 1
      Add-MarkdownHtmlAttribute -Element $paragraph -Property @{ onlykey = 'onlyval' } -Confirm:$false
      $plainAttrs = Select-MarkdownHtmlAttribute -Element $paragraph

      $result = $plainAttrs | ConvertFrom-MarkdownHtmlAttribute

      [string]::IsNullOrEmpty($result.Id) | Should-BeTrue
      $result.Classes | Should-BeNull
      $result.Properties['onlykey'] | Should-Be 'onlyval'
    }
  }
}

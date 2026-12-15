
Describe 'Set-MarkdownHtmlAttribute' -Tags @('unit') {
  Context 'When overwriting all fields' {
    It 'Should replace the id, classes, and properties entirely' {
      $doc = Import-Markdown -Content '# Heading {#old-id .old-cls key1=old}'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Set-MarkdownHtmlAttribute -Element $heading -Id 'new-id' -Class 'new-cls' -Property @{ key2 = 'new' } -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      $attrs.Id | Should-Be 'new-id'
      @($attrs.Classes) | Should-BeCollection @('new-cls')
      @($attrs.Properties).Count | Should-Be 1
      ($attrs.Properties | Where-Object Key -eq 'key2').Value | Should-Be 'new'
    }
  }

  Context 'When fields are omitted' {
    It 'Should clear anything not specified' {
      $doc = Import-Markdown -Content '# Heading {#old-id .old-cls key1=old}'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Set-MarkdownHtmlAttribute -Element $heading -Id 'new-id' -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      $attrs.Id | Should-Be 'new-id'
      $attrs.Classes | Should-BeNull
      $attrs.Properties | Should-BeNull
    }

    It 'Should result in an empty HtmlAttributes when nothing is given' {
      $doc = Import-Markdown -Content '# Heading {#old-id .old-cls key1=old}'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Set-MarkdownHtmlAttribute -Element $heading -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      [string]::IsNullOrEmpty($attrs.Id) | Should-BeTrue
      $attrs.Classes | Should-BeNull
      $attrs.Properties | Should-BeNull
    }
  }

  Context 'When the element has no existing attributes' {
    It 'Should attach a new HtmlAttributes' {
      $doc = Import-Markdown -Content 'Plain paragraph.'
      $paragraph = $doc | Select-MarkdigDescendant -Type 'Markdig.Syntax.ParagraphBlock' | Select-Object -First 1
      Set-MarkdownHtmlAttribute -Element $paragraph -Id 'created' -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $paragraph
      $attrs.Id | Should-Be 'created'
    }
  }

  Context 'When using -PassThru' {
    It 'Should return the new HtmlAttributes' {
      $doc = Import-Markdown -Content '# Heading'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      $result = Set-MarkdownHtmlAttribute -Element $heading -Id 'x' -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([Markdig.Renderers.Html.HtmlAttributes])
    }

    It 'Should not return anything without -PassThru' {
      $doc = Import-Markdown -Content '# Heading'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      $result = Set-MarkdownHtmlAttribute -Element $heading -Id 'x' -Confirm:$false

      $result | Should-BeNull
    }
  }

  Context 'When -WhatIf is specified' {
    It 'Should not modify the element' {
      $doc = Import-Markdown -Content '# Heading {#old-id}'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Set-MarkdownHtmlAttribute -Element $heading -Id 'new-id' -WhatIf

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      $attrs.Id | Should-Be 'old-id'
    }
  }
}

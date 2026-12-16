
Describe 'Remove-MarkdownHtmlAttribute' -Tags @('unit') {
  Context 'When removing a class' {
    It 'Should remove only the given class' {
      $doc = Import-Markdown -Content '# Heading {.cls1 .cls2}'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Remove-MarkdownHtmlAttribute -Element $heading -Class 'cls1' -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      @($attrs.Classes) | Should-BeCollection @('cls2')
    }
  }

  Context 'When removing a property' {
    It 'Should remove only the given property key' {
      $doc = Import-Markdown -Content '# Heading {key1=a key2=b}'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Remove-MarkdownHtmlAttribute -Element $heading -Property 'key1' -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      ($attrs.Properties | Where-Object Key -eq 'key1') | Should-BeNull
      ($attrs.Properties | Where-Object Key -eq 'key2').Value | Should-Be 'b'
    }
  }

  Context 'When clearing the id' {
    It 'Should clear the id but keep other attributes' {
      $doc = Import-Markdown -Content '# Heading {#my-id .cls1}'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Remove-MarkdownHtmlAttribute -Element $heading -Id -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      [string]::IsNullOrEmpty($attrs.Id) | Should-BeTrue
      @($attrs.Classes) | Should-BeCollection @('cls1')
    }
  }

  Context 'When using -All' {
    It 'Should detach the entire HtmlAttributes' {
      $doc = Import-Markdown -Content '# Heading {#my-id .cls1}'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Remove-MarkdownHtmlAttribute -Element $heading -All -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      $attrs | Should-BeNull
    }
  }

  Context 'When the element has no attributes' {
    It 'Should do nothing without throwing' {
      $doc = Import-Markdown -Content 'Plain paragraph.'
      $paragraph = $doc | Select-MarkdigDescendant -Type 'Markdig.Syntax.ParagraphBlock' | Select-Object -First 1
      { Remove-MarkdownHtmlAttribute -Element $paragraph -Class 'foo' -Confirm:$false } | Should -Not -Throw

      $attrs = Select-MarkdownHtmlAttribute -Element $paragraph
      $attrs | Should-BeNull
    }
  }

  Context 'When using -PassThru' {
    It 'Should return the HtmlAttributes' {
      $doc = Import-Markdown -Content '# Heading {.cls1}'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      $result = Remove-MarkdownHtmlAttribute -Element $heading -Class 'cls1' -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([Markdig.Renderers.Html.HtmlAttributes])
    }
  }

  Context 'When -WhatIf is specified' {
    It 'Should not modify the element' {
      $doc = Import-Markdown -Content '# Heading {.cls1}'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Remove-MarkdownHtmlAttribute -Element $heading -Class 'cls1' -WhatIf

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      @($attrs.Classes) | Should-BeCollection @('cls1')
    }
  }
}


Describe 'Update-MarkdownHtmlAttribute' -Tags @('unit') {
  Context 'When changing only the id' {
    It 'Should overwrite the id and leave classes untouched' {
      $doc = Import-Markdown -Content '# Heading {#old-id .cls1}'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Update-MarkdownHtmlAttribute -Element $heading -Id 'new-id' -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      $attrs.Id | Should-Be 'new-id'
      @($attrs.Classes) | Should-BeCollection @('cls1')
    }
  }

  Context 'When changing the class list' {
    It 'Should replace the entire class list' {
      $doc = Import-Markdown -Content '# Heading {#my-id .cls1 .cls2}'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Update-MarkdownHtmlAttribute -Element $heading -Class 'new-cls' -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      @($attrs.Classes) | Should-BeCollection @('new-cls')
      $attrs.Id | Should-Be 'my-id'
    }

    It 'Should clear the class list when given an empty array' {
      $doc = Import-Markdown -Content '# Heading {.cls1}'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Update-MarkdownHtmlAttribute -Element $heading -Class @() -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      @($attrs.Classes).Count | Should-Be 0
    }
  }

  Context 'When merging properties' {
    It 'Should overwrite an existing key and add a new one' {
      $doc = Import-Markdown -Content '# Heading {key1=old}'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Update-MarkdownHtmlAttribute -Element $heading -Property @{ key1 = 'new'; key2 = 'added' } -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      ($attrs.Properties | Where-Object Key -eq 'key1').Value | Should-Be 'new'
      ($attrs.Properties | Where-Object Key -eq 'key2').Value | Should-Be 'added'
      @($attrs.Properties).Count | Should-Be 2
    }
  }

  Context 'When the element has no existing attributes' {
    It 'Should create attributes with the given values' {
      $doc = Import-Markdown -Content 'Plain paragraph.'
      $paragraph = $doc | Select-MarkdigDescendant -Type 'Markdig.Syntax.ParagraphBlock' | Select-Object -First 1
      Update-MarkdownHtmlAttribute -Element $paragraph -Id 'created' -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $paragraph
      $attrs.Id | Should-Be 'created'
    }
  }

  Context 'When using -PassThru' {
    It 'Should return the HtmlAttributes' {
      $doc = Import-Markdown -Content '# Heading'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      $result = Update-MarkdownHtmlAttribute -Element $heading -Id 'x' -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([Markdig.Renderers.Html.HtmlAttributes])
    }

    It 'Should not return anything without -PassThru' {
      $doc = Import-Markdown -Content '# Heading'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      $result = Update-MarkdownHtmlAttribute -Element $heading -Id 'x' -Confirm:$false

      $result | Should-BeNull
    }
  }

  Context 'When -WhatIf is specified' {
    It 'Should not modify the element' {
      $doc = Import-Markdown -Content '# Heading {#old-id}'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Update-MarkdownHtmlAttribute -Element $heading -Id 'new-id' -WhatIf

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      $attrs.Id | Should-Be 'old-id'
    }
  }
}


Describe 'Add-MarkdownHtmlAttribute' -Tags @('unit') {
  Context 'When the element has no existing attributes' {
    # A plain paragraph (unlike a heading - AutoIdentifiers gives every heading an Id)
    # has no attributes at all until something attaches them.
    It 'Should create and attach a new HtmlAttributes with the given id' {
      $doc = Import-Markdown -Content 'Plain paragraph.'
      $paragraph = $doc | Select-MarkdigDescendant -Type 'Markdig.Syntax.ParagraphBlock' | Select-Object -First 1
      Add-MarkdownHtmlAttribute -Element $paragraph -Id 'new-id' -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $paragraph
      $attrs.Id | Should-Be 'new-id'
    }

    It 'Should add classes' {
      $doc = Import-Markdown -Content 'Plain paragraph.'
      $paragraph = $doc | Select-MarkdigDescendant -Type 'Markdig.Syntax.ParagraphBlock' | Select-Object -First 1
      Add-MarkdownHtmlAttribute -Element $paragraph -Class 'foo', 'bar' -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $paragraph
      @($attrs.Classes) | Should-BeCollection @('foo', 'bar')
    }

    It 'Should add properties' {
      $doc = Import-Markdown -Content 'Plain paragraph.'
      $paragraph = $doc | Select-MarkdigDescendant -Type 'Markdig.Syntax.ParagraphBlock' | Select-Object -First 1
      Add-MarkdownHtmlAttribute -Element $paragraph -Property @{ 'data-x' = '1' } -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $paragraph
      ($attrs.Properties | Where-Object Key -eq 'data-x').Value | Should-Be '1'
    }
  }

  Context 'When the element already has attributes' {
    It 'Should not overwrite an existing id' {
      $doc = Import-Markdown -Content "# Heading {#original-id}"
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Add-MarkdownHtmlAttribute -Element $heading -Id 'ignored' -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      $attrs.Id | Should-Be 'original-id'
    }

    It 'Should not duplicate an existing class' {
      $doc = Import-Markdown -Content "# Heading {.cls1}"
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Add-MarkdownHtmlAttribute -Element $heading -Class 'cls1', 'cls2' -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      @($attrs.Classes) | Should-BeCollection @('cls1', 'cls2')
    }

    It 'Should not overwrite an existing property value' {
      $doc = Import-Markdown -Content "# Heading {key=original}"
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      Add-MarkdownHtmlAttribute -Element $heading -Property @{ key = 'ignored' } -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $heading
      ($attrs.Properties | Where-Object Key -eq 'key').Value | Should-Be 'original'
    }
  }

  Context 'When accepting a MarkdigElement (ListItemBlock''s paragraph)' {
    It 'Should attach attributes to the raw element' {
      $doc = Import-Markdown -Content '- Item one'
      $item = $doc | Select-MarkdownListItemBlock | Select-Object -First 1
      $paragraph = $item.Element[0]
      Add-MarkdownHtmlAttribute -Element $paragraph -Class 'highlighted' -Confirm:$false

      $attrs = Select-MarkdownHtmlAttribute -Element $paragraph
      @($attrs.Classes) | Should-BeCollection @('highlighted')
    }
  }

  Context 'When using -PassThru' {
    It 'Should return the HtmlAttributes' {
      $doc = Import-Markdown -Content '# Plain Heading'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      $result = Add-MarkdownHtmlAttribute -Element $heading -Class 'foo' -PassThru -Confirm:$false

      Should-HaveType -Actual $result -Expected ([Markdig.Renderers.Html.HtmlAttributes])
    }

    It 'Should not return anything without -PassThru' {
      $doc = Import-Markdown -Content '# Plain Heading'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      $result = Add-MarkdownHtmlAttribute -Element $heading -Class 'foo' -Confirm:$false

      $result | Should-BeNull
    }
  }

  Context 'When -WhatIf is specified' {
    It 'Should not modify the element' {
      $doc = Import-Markdown -Content 'Plain paragraph.'
      $paragraph = $doc | Select-MarkdigDescendant -Type 'Markdig.Syntax.ParagraphBlock' | Select-Object -First 1
      Add-MarkdownHtmlAttribute -Element $paragraph -Class 'foo' -WhatIf

      $attrs = Select-MarkdownHtmlAttribute -Element $paragraph
      $attrs | Should-BeNull
    }
  }
}

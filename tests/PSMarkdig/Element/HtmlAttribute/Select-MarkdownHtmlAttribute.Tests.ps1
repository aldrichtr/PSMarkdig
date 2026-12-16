
Describe 'Select-MarkdownHtmlAttribute' -Tags @('unit') {
  BeforeAll {
    $markdown = @"
# Heading {#my-id .cls1 .cls2 key=val}

Paragraph with no attributes.

- Item one {.task-item}
- Item two
"@
    $doc = Import-Markdown -Content $markdown
  }

  Context 'When the element has attributes' {
    It 'Should return the HtmlAttributes attached to a heading' {
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      $attrs = Select-MarkdownHtmlAttribute -Element $heading

      Should-HaveType -Actual $attrs -Expected ([Markdig.Renderers.Html.HtmlAttributes])
      $attrs.Id | Should-Be 'my-id'
      @($attrs.Classes) | Should-BeCollection @('cls1', 'cls2')
    }

    It 'Should return the HtmlAttributes attached to a list item''s paragraph (MarkdigElement input)' {
      # The generic-attribute syntax attaches to the inline content it trails - here, the
      # ParagraphBlock inside the ListItemBlock, not the ListItemBlock itself.
      $item = $doc | Select-MarkdownListItemBlock | Select-Object -First 1
      $paragraph = $item.Element[0]
      $attrs = Select-MarkdownHtmlAttribute -Element $paragraph

      Should-HaveType -Actual $attrs -Expected ([Markdig.Renderers.Html.HtmlAttributes])
      @($attrs.Classes) | Should-BeCollection @('task-item')
    }

    It 'Should accept input from the pipeline' {
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      $attrs = $heading | Select-MarkdownHtmlAttribute

      $attrs.Id | Should-Be 'my-id'
    }
  }

  Context 'When the element has no attributes' {
    It 'Should return $null' {
      $item = $doc | Select-MarkdownListItemBlock | Select-Object -Last 1
      $attrs = Select-MarkdownHtmlAttribute -Element $item

      $attrs | Should-BeNull
    }
  }

  Context 'When given an unsupported type' {
    It 'Should throw' {
      { Select-MarkdownHtmlAttribute -Element 'not an element' } | Should -Throw
    }
  }
}

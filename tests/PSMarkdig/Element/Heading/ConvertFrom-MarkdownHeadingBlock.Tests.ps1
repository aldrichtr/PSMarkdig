
Describe 'ConvertFrom-MarkdownHeadingBlock' -Tags @('unit', 'Heading') {
  BeforeAll {
    $markdown = @"
# Plain Title

## [Link Title](https://example.com)
"@
    $doc = Import-Markdown -Content $markdown
  }

  Context 'When the heading has plain text' {
    BeforeAll {
      $heading = $doc | Select-MarkdownHeadingBlock -Level 1 | Select-Object -First 1
    }

    It 'Should return the heading text' {
      $heading | ConvertFrom-MarkdownHeadingBlock | Should-Be 'Plain Title'
    }
  }

  Context 'When the heading contains a link' {
    BeforeAll {
      $heading = $doc | Select-MarkdownHeadingBlock -Level 2 | Select-Object -First 1
    }

    It 'Should recreate the markdown link syntax by default' {
      $heading | ConvertFrom-MarkdownHeadingBlock | Should-Be '[Link Title](https://example.com)'
    }

    It 'Should return only the link text with -NoLink' {
      $heading | ConvertFrom-MarkdownHeadingBlock -NoLink | Should-Be 'Link Title'
    }
  }

  Context 'When converting multiple headings from the pipeline' {
    It 'Should not accumulate text across items' {
      $results = $doc | Select-MarkdownHeadingBlock | ConvertFrom-MarkdownHeadingBlock
      @($results) | Should-BeCollection @('Plain Title', '[Link Title](https://example.com)')
    }
  }

  Context 'When using the Format-HeadingText alias' {
    It 'Should behave the same as ConvertFrom-MarkdownHeadingBlock' {
      $heading = $doc | Select-MarkdownHeadingBlock -Level 1 | Select-Object -First 1
      $heading | Format-HeadingText | Should-Be 'Plain Title'
    }
  }
}

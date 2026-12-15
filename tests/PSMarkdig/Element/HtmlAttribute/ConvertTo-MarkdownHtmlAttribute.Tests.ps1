
Describe 'ConvertTo-MarkdownHtmlAttribute' -Tags @('unit') {
  Context 'Using -Id/-Class/-Property' {
    It 'Should build a detached HtmlAttributes with the given fields' {
      $result = ConvertTo-MarkdownHtmlAttribute -Id 'my-id' -Class 'cls1', 'cls2' -Property @{ key1 = 'val1' }

      Should-HaveType -Actual $result -Expected ([Markdig.Renderers.Html.HtmlAttributes])
      $result.Id | Should-Be 'my-id'
      @($result.Classes) | Should-BeCollection @('cls1', 'cls2')
      ($result.Properties | Where-Object Key -eq 'key1').Value | Should-Be 'val1'
    }

    It 'Should not be attached to any element' {
      $result = ConvertTo-MarkdownHtmlAttribute -Id 'my-id'

      $result.Parent | Should-BeNull
    }
  }

  Context 'Using -InputObject with a hashtable' {
    It 'Should build a detached HtmlAttributes from the hashtable fields' {
      $input = @{ Id = 'my-id'; Classes = @('cls1'); Properties = @{ key1 = 'val1' } }
      $result = ConvertTo-MarkdownHtmlAttribute -InputObject $input

      $result.Id | Should-Be 'my-id'
      @($result.Classes) | Should-BeCollection @('cls1')
      ($result.Properties | Where-Object Key -eq 'key1').Value | Should-Be 'val1'
    }

    It 'Should accept a hashtable from the pipeline' {
      $input = @{ Id = 'piped-id' }
      $result = $input | ConvertTo-MarkdownHtmlAttribute

      $result.Id | Should-Be 'piped-id'
    }
  }

  Context 'Using -InputObject with a PSCustomObject (round-trip with ConvertFrom)' {
    It 'Should round-trip through ConvertFrom-MarkdownHtmlAttribute' {
      $doc = Import-Markdown -Content '# Heading {#my-id .cls1 key1=val1}'
      $heading = $doc | Select-MarkdownHeadingBlock | Select-Object -First 1
      $original = Select-MarkdownHtmlAttribute -Element $heading
      $converted = $original | ConvertFrom-MarkdownHtmlAttribute

      $result = $converted | ConvertTo-MarkdownHtmlAttribute

      $result.Id | Should-Be 'my-id'
      @($result.Classes) | Should-BeCollection @('cls1')
      ($result.Properties | Where-Object Key -eq 'key1').Value | Should-Be 'val1'
    }
  }

  Context 'When no fields are given' {
    It 'Should return an empty HtmlAttributes' {
      $result = ConvertTo-MarkdownHtmlAttribute

      [string]::IsNullOrEmpty($result.Id) | Should-BeTrue
      $result.Classes | Should-BeNull
      $result.Properties | Should-BeNull
    }
  }
}

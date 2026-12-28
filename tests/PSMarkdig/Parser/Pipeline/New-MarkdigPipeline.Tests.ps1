
Describe 'New-MarkdigPipeline' -Tags @('unit') {
  Context 'When called with defaults' {
    BeforeAll {
      $pipeline = New-MarkdigPipeline
    }

    It 'Should return a MarkdownPipeline' {
      $pipeline | Should-HaveType ([Markdig.MarkdownPipeline])
    }

    It 'Should have extensions loaded' {
      $pipeline.Extensions.Count | Should-BeGreaterThan 10
    }

    It 'Should include YamlFrontMatter extension' {
      $names = $pipeline.Extensions | ForEach-Object { $_.GetType().Name }
      $names | Should-Any { $_ -like '*YamlFrontMatter*' }
    }
  }

  Context 'When called with -IgnoreTrivia' {
    BeforeAll {
      $pipeline = New-MarkdigPipeline -IgnoreTrivia
    }

    It 'Should still return a valid pipeline' {
      $pipeline | Should-HaveType ([Markdig.MarkdownPipeline])
    }
  }

  Context 'When called with custom extensions' {
    BeforeAll {
      $pipeline = New-MarkdigPipeline -Extensions 'pipetables'
    }

    It 'Should build a pipeline with the specified extensions' {
      $pipeline | Should-HaveType ([Markdig.MarkdownPipeline])
    }

    It 'Should have fewer extensions than the default' {
      $defaultPipeline = New-MarkdigPipeline
      $pipeline.Extensions.Count | Should-BeLessThan $defaultPipeline.Extensions.Count
    }
  }
}

Describe 'New-MarkdigPipeline -Extensions shortcodes' -Tags @('unit') {
  It 'accepts string shortcodes' {
    $pipeline = New-MarkdigPipeline -Extensions 'pipetables','yaml'
    $pipeline.Extensions | Should-NotBeNull
    @($pipeline.Extensions).Count | Should-BeGreaterThan 0
  }

  It 'accepts plus-joined shortcodes' {
    { New-MarkdigPipeline -Extensions 'advanced+yaml' } | Should -Not -Throw
  }

  It 'does NOT require PSMarkdig.MarkdownExtensionInfo objects' {
    { New-MarkdigPipeline -Extensions 'pipetables' } | Should -Not -Throw
  }

  It 'enables Mathematics (not Mathmatics)' {
    $pipeline = New-MarkdigPipeline
    @($pipeline.Extensions | Where-Object { $_.GetType().Name -eq 'MathExtension' }).Count | Should-BeGreaterThan 0
  }

  It 'enables EmojiAndSmiley on the default pipeline, with ASCII smileys/arrows disabled' {
    $pipeline = New-MarkdigPipeline
    $emoji = $pipeline.Extensions | Where-Object { $_.GetType().Name -eq 'EmojiExtension' }
    $emoji | Should-NotBeNull
    @($emoji).Count | Should-Be 1
    # UseEmojiAndSmiley($false)'s effect isn't exposed as a property on the extension instance
    # (see New-MarkdigPipeline.ps1's notes); verify it behaviorally instead: an ASCII arrow must
    # survive parse+render unchanged, not get rewritten to a Unicode glyph.
    $html = [Markdig.Markdown]::ToHtml('A -> B', $pipeline)
    $html | Should-MatchString '-&gt;'
  }
}
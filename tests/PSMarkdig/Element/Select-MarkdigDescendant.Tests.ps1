
Describe 'Select-MarkdigDescendant' -Tags @('unit') {
  BeforeAll {
    $markdown = @"
---
title: Test
---

# Heading 1

Paragraph one.

## Heading 2

- List item 1
- List item 2

``````powershell
Get-Process
``````
"@
    $doc = Import-Markdown -Content $markdown
  }

  Context 'When piped a MarkdigDocument wrapper' {
    It 'Should accept a MarkdigDocument on the pipeline' {
      $results = $doc | Select-MarkdigDescendant
      $results | Should-NotBeNull
    }

    It 'Should return multiple descendants' {
      $results = $doc | Select-MarkdigDescendant
      @($results).Count | Should-BeGreaterThan 1
    }
  }

  Context 'When passed as a positional argument' {
    It 'Should accept a MarkdigDocument as Position 0' {
      $results = Select-MarkdigDescendant $doc
      $results | Should-NotBeNull
    }
  }

  Context 'When filtering by type' {
    It 'Should return only HeadingBlock elements for -Type HeadingBlock' {
      $headings = $doc | Select-MarkdigDescendant -Type 'HeadingBlock'
      $headings | Should-NotBeNull
      $headings | Should-All { $_ -is [Markdig.Syntax.HeadingBlock] }
    }

    It 'Should return FencedCodeBlock elements' {
      $codeBlocks = $doc | Select-MarkdigDescendant -Type 'FencedCodeBlock'
      $codeBlocks | Should-NotBeNull
      @($codeBlocks).Count | Should-Be 1
    }

    It 'Should accept a fully-qualified type name' {
      $headings = $doc | Select-MarkdigDescendant -Type 'Markdig.Syntax.HeadingBlock'
      $headings | Should-NotBeNull
    }

    It 'Should throw for an invalid type' {
      { $doc | Select-MarkdigDescendant -Type 'NotARealType' } | Should-Throw
    }
  }

  Context 'When passed a raw MarkdownObject (backward compat)' {
    It 'Should still work with a raw MarkdownDocument using positional binding' {
      $results = Select-MarkdigDescendant $doc.Ast
      $results | Should-NotBeNull
    }
  }

  Context 'When passed an invalid type' {
    It 'Should throw for a non-Markdig object' {
      { Select-MarkdigDescendant 'just a string' } | Should-Throw
    }
  }

  Context 'When the matched type is itself enumerable (e.g. ListBlock implements IList<Block>)' {
    BeforeAll {
      $listDoc = Import-Markdown -Content "- List item 1`n- List item 2"

      # Accumulates each pipeline value with the comma operator so appending to the array
      # doesn't itself re-introduce a second unroll; this isolates what Select-MarkdigDescendant
      # itself hands to a ValueFromPipeline consumer, which is how a caller like
      # Select-MarkdownListBlock will bind it.
      function Test-Consumer {
        param([Parameter(ValueFromPipeline)]$Item)
        begin { $script:consumed = @() }
        process { $script:consumed += , $Item }
      }
    }

    It 'Should return exactly one ListBlock, not its unrolled ListItemBlock children, when captured via direct assignment' {
      # NOTE: don't wrap $result in @() here - ListBlock is itself IEnumerable<ListItemBlock>,
      # so @() would unroll a correctly-returned scalar ListBlock into its own children. Asserting
      # the scalar type directly is the actual regression check: before the fix, $result would be
      # an Object[] of 2 ListItemBlocks instead of a single ListBlock.
      $result = $listDoc | Select-MarkdigDescendant -Type 'ListBlock'
      Should-HaveType -Actual $result -Expected ([Markdig.Syntax.ListBlock])
    }

    It 'Should bind exactly one ListBlock to a downstream pipeline parameter, not its unrolled ListItemBlock children' {
      $listDoc | Select-MarkdigDescendant -Type 'ListBlock' | Test-Consumer
      $script:consumed.Count | Should-Be 1
      Should-HaveType -Actual $script:consumed[0] -Expected ([Markdig.Syntax.ListBlock])
    }

    It 'Should not change behavior for non-enumerable single matches captured via direct assignment' {
      $headingDoc = Import-Markdown -Content '# Heading'
      $result = $headingDoc | Select-MarkdigDescendant -Type 'HeadingBlock'
      @($result).Count | Should-Be 1
      Should-HaveType -Actual (@($result)[0]) -Expected ([Markdig.Syntax.HeadingBlock])
    }

    It 'Should return two separate ListBlock elements, not their combined ListItemBlock children, for a document with two lists' {
      $twoListDoc = Import-Markdown -Content "- A`n- B`n`n1. C`n2. D"
      $result = $twoListDoc | Select-MarkdigDescendant -Type 'ListBlock'
      @($result).Count | Should-Be 2
      $result | Should-All { $_ -is [Markdig.Syntax.ListBlock] }
    }
  }
}
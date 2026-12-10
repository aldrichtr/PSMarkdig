
Describe 'MarkdigElement' -Tags @('unit') {
  BeforeAll {
    $doc = Import-Markdown -Content "- Item one`n- Item two"
    $rawList = $doc.Ast[0]
  }

  Context 'Construction' {
    It 'wraps the raw Markdig element' {
      $wrapped = [MarkdigElement]::new($rawList, $doc)
      [object]::ReferenceEquals($wrapped.Element, $rawList) | Should-BeTrue
    }

    It 'carries the owning MarkdigDocument' {
      $wrapped = [MarkdigElement]::new($rawList, $doc)
      $wrapped.Document | Should-Be $doc
    }

    It 'accepts a $null Document for a detached element' {
      $wrapped = [MarkdigElement]::new($rawList, $null)
      $wrapped.Document | Should-BeNull
    }
  }

  Context 'Pipeline safety' {
    It 'is not itself enumerable, unlike the element it wraps' {
      # $rawList (a ListBlock) is IEnumerable, so piping it would unroll it into its
      # ListItemBlock children. MarkdigElement must not have this problem.
      $wrapped = [MarkdigElement]::new($rawList, $doc)
      $wrapped -is [System.Collections.IEnumerable] | Should-BeFalse
    }

    It 'survives the pipeline as a single scalar object' {
      $wrapped = [MarkdigElement]::new($rawList, $doc)
      $result = $wrapped | ForEach-Object { $_ }
      @($result).Count | Should-Be 1
      [object]::ReferenceEquals($result.Element, $rawList) | Should-BeTrue
    }

    It 'survives being piped from a stored variable' {
      # The hazard MarkdigElement exists to close (ADR-0015): piping a captured
      # variable that holds a raw enumerable Markdig value unrolls it at the pipe
      # operator itself. A MarkdigElement-wrapped variable must not have this problem.
      $wrapped = [MarkdigElement]::new($rawList, $doc)
      $piped = $wrapped | ForEach-Object { $_ }
      Should-HaveType -Actual $piped -Expected ([MarkdigElement])
    }
  }

  Context 'ToString' {
    It 'includes the wrapped element type name' {
      $wrapped = [MarkdigElement]::new($rawList, $doc)
      $wrapped.ToString() | Should-MatchString 'ListBlock'
    }
  }
}

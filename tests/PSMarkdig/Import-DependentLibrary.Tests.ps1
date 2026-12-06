
Describe 'Markdig assembly loading' -Tags @('unit', 'module') {
  Context 'When loading Markdig' {
    BeforeAll {
      $markdigAssemblies = @(
        [System.AppDomain]::CurrentDomain.GetAssemblies() | Where-Object {
          ($_.GetName().Name -eq 'Markdig')
        }
      )
      $asm = $markdigAssemblies | Where-Object { $_.Location -like '*PSMarkdig\bin*' } | Select-Object -First 1
    }

    It 'Should load Markdig from the module bin' {
      $asm | Should-NotBeNull
    }

    It 'Should load exactly one (unsigned) Markdig assembly' {
      # Single-Markdig loading: RequiredAssemblies, no second Import-DependentLibrary call.
      # PowerShell's own Markdig.Signed is a separate name and is excluded.
      $markdigAssemblies.Count | Should-Be 1
    }

    It 'Should load the pinned version (1.6.0)' {
      $asm.GetName().Version.ToString() | Should-MatchString '^1\.6'
    }
  }

  Context 'Import-DependentLibrary error handling' {
    It 'Should throw for a non-existent library name' {
      { Import-DependentLibrary -Name 'FakeLibrary' -DotNetVersion '10.0' -LibraryVersion '1.0.0' } | Should-Throw
    }
  }
}

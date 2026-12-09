
Describe 'PlatyPS command-help docs' -Tags @('unit', 'docs') {
  BeforeDiscovery {
    $script:platyPSAvailable = [bool](Get-Module -ListAvailable Microsoft.PowerShell.PlatyPS)
    $script:docsDir = Join-Path $PSScriptRoot '..' '..' 'docs' 'PSMarkdig'
    $script:mdFiles = @(Get-ChildItem -Path $script:docsDir -Filter '*.md' -ErrorAction SilentlyContinue |
      Where-Object BaseName -ne 'PSMarkdig')
  }

  BeforeAll {
    if ($platyPSAvailable) { Import-Module Microsoft.PowerShell.PlatyPS }
  }

  It 'Should have generated at least one command-help markdown file' -Skip:(-not $platyPSAvailable) {
    $mdFiles.Count | Should-BeGreaterThan 0
  }

  Context 'When validating <_.Name>' -ForEach $mdFiles {
    BeforeAll { $script:file = $_ }

    It 'Should be a valid platyPS CommandHelp document' -Skip:(-not $platyPSAvailable) {
      Test-MarkdownCommandHelp -Path $file.FullName | Should-BeTrue
    }
  }
}

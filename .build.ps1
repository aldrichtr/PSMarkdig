#-------------------------------------------------------------------------------
# Invoke-Build script for PSMarkdig (ModuleBuilder packaging)
# Mirrors ../PowerGit `PowerGit.build.ps1` ModuleBuilder workflow, adapted:
# PSMarkdig is pure PowerShell (no `dotnet publish`); `dotnet-gitversion` -> `git describe`;
# PSDepend optional; `dotnet` optional (shipped Markdig + tracked DLL fallback).
#-------------------------------------------------------------------------------

$script:Project = @{
  Name      = 'PSMarkdig'
  Artifacts = (Join-Path $PSScriptRoot 'out')
  Source    = (Join-Path $PSScriptRoot 'source')
  ModuleDir = (Join-Path $PSScriptRoot 'source' 'PSMarkdig')
  Stage     = (Join-Path $PSScriptRoot 'stage')
  Tests     = (Join-Path $PSScriptRoot 'tests')
  Docs      = (Join-Path $PSScriptRoot 'docs' 'PSMarkdig')
  Manifest  = 'PSMarkdig.psd1'
  Module    = 'PSMarkdig.psm1'
  Markdig   = 'bin/Markdig.dll'
}

function Resolve-SemVer {
  # Prefer GitVersion (matches ../PowerGit `dotnet-gitversion`) when present; otherwise
  # `dotnet` is not required -> git tag + commits-since + short SHA (AGENTS.md). git optional; null-safe.
  if (Get-Command 'dotnet-gitversion' -ErrorAction SilentlyContinue) {
    try { $gv = dotnet-gitversion | ConvertFrom-Json; if ($gv.SemVer) { return $gv.SemVer } } catch { }
  }
  $sha = ''; $desc = ''
  if (Get-Command 'git' -ErrorAction SilentlyContinue) {
    $desc = git -C $PSScriptRoot describe --tags --match 'v*' --long 2>$null
    if ($LASTEXITCODE -eq 0 -and $desc) { return ("$desc".Trim() -replace '^v', '') }
    $raw = git -C $PSScriptRoot rev-parse --short HEAD 2>$null
    if ($raw) { $sha = "$raw".Trim() }
  }
  if ($sha) { return "0.1.0-$sha" }
  return '0.1.0'
}

task Validate {
  if (-not (Get-Module -ListAvailable ModuleBuilder)) {
    throw 'ModuleBuilder is required. Install-PSResource ModuleBuilder (or `Invoke-PSDepend ./requirements.psd1`).'
  }
  foreach ($dir in @('Artifacts', 'Stage')) {
    $dirPath = $Project[$dir]
    if (-not (Test-Path $dirPath)) { $null = New-Item -Path $dirPath -ItemType Directory -Force }
  }
}

# Pure-PowerShell module: nothing to `dotnet publish`. Kept as a no-op hook.
task Compile -Before Test { }

task Test -Before Package {
  Import-Module (Join-Path $Project.ModuleDir $Project.Manifest) -Force
  Invoke-Pester -Path $Project.Tests -Output Normal
}

task generateBuildConfig -Before Package {
  $modBuilderConfigPath = (Join-Path $Project.ModuleDir 'build.psd1')
  $generatedFileWarning = (@(
    ('#' * 80), '## ModuleBuilder Configuration File', ('#' * 80),
    '## Do not make changes to this file, it will be overwritten by the build', ('#' * 80),
    "## Generated at $(Get-Date -Format 'yyyy.MM.dd HH:mm')"
  ) -join "`n")
  $semver = Resolve-SemVer
  $generatedFileWarning | Set-Content $modBuilderConfigPath
  @(
    '@{',
    "    OutputDirectory = '..\..\stage'",
    '    UnversionedOutputDirectory = $false',
    "    CopyPaths = @('bin')",
    "    Target = 'CleanBuild'",
    "    SourceDirectories = @('public', 'private', 'classes', 'enum')",
    "    SemVer = '$semver'",
    "    PublicFilter = '*.ps1'",
    "    Suffix = 'suffix.ps1'",
    '}'
  ) -join "`n" | Add-Content $modBuilderConfigPath
}

task Package -Before Verify {
  $semver = Resolve-SemVer

  # Prefer `dotnet restore` for NuGet assembly deps (PSMarkdig.csproj) when dotnet is available;
  # otherwise fall back to shipped/tracked bin/markdig/1.6.0 + RequiredAssemblies + CopyPaths.
  $dotnet = Get-Command 'dotnet' -ErrorAction SilentlyContinue
  $csproj = Join-Path $Project.ModuleDir 'PSMarkdig.csproj'
  if ($dotnet -and (Test-Path $csproj)) { dotnet restore $csproj }
  else { Write-Host 'dotnet not available; using shipped Markdig + shipped bin (no restore).' }

  $result = Build-Module -SourcePath $Project.ModuleDir -SemVer $semver -Passthru
  $manifest = $result.Path
  $moduleBase = $result.ModuleBase

  # RequiredAssemblies: ship Markdig.dll. Mirror ../PowerGit:
  #   $assemblyDir = <moduleBase>/bin ; Get-ChildItem bin/*.dll | Resolve-Path -Relative
  # (CopyPaths='bin'; root bin/Markdig.dll.)
  $assemblyDir = Join-Path $moduleBase 'bin'
  $markdigDll = Join-Path $moduleBase $Project.Markdig
  if (-not (Test-Path $markdigDll)) { $markdigDll = Join-Path $Project.ModuleDir $Project.Markdig }
  $copiedAssemblies = @()
  if (Test-Path $assemblyDir) {
    $copiedAssemblies = @(Get-ChildItem -Path (Join-Path $assemblyDir '*.dll') -Recurse |
      Where-Object { $_.FullName -notmatch '1\.1\.2' } |
      Resolve-Path -Relative -RelativeBasePath $moduleBase)
  }
  # RequiredAssemblies: prefer PowerGit-style full list if present; else pinned Markdig.
  if ($copiedAssemblies.Count -gt 0 -and (Test-Path (Join-Path $assemblyDir 'Markdig.dll'))) {
    $requiredAssemblies = $copiedAssemblies
  } elseif (Test-Path $markdigDll) {
    $requiredAssemblies = @([System.IO.Path]::GetRelativePath($moduleBase, (Resolve-Path $markdigDll).Path))
  } else { $requiredAssemblies = @(); Write-Warning "Markdig.dll not found; leaving RequiredAssemblies from source psd1" }
  # Private plumbing stays private in the built module: explicit PUBLIC-only exports.
  $publicDir = Join-Path $Project.ModuleDir 'public'
  $publicFns = @(Get-ChildItem $publicDir -Recurse -Filter *.ps1 | ForEach-Object { $_.BaseName } | Sort-Object)
  $knownAliases = @('Update-MarkdownFrontMatter', 'Update-FrontMatter')
  try {
    Update-ModuleManifest -Path $manifest `
      -FunctionsToExport $publicFns `
      -AliasesToExport $knownAliases `
      -CmdletsToExport @() `
      -RequiredAssemblies $requiredAssemblies
  } catch { throw "Could not finalize manifest`n$_" }
}

# Compiles docs/PSMarkdig/*.md (platyPS CommandHelp markdown) into MAML updatable help and
# installs it into the staged module's en-US folder, per the official platyPS Step-4 pattern:
#   Measure-PlatyPSMarkdown | Where Filetype -match 'CommandHelp' | Import-MarkdownCommandHelp |
#   Export-MamlCommandHelp -OutputFolder <dir>
# Standalone task (not yet wired into the default build chain).
task buildPlatyPSDocs {
  if (-not (Get-Module -ListAvailable Microsoft.PowerShell.PlatyPS)) {
    throw 'Microsoft.PowerShell.PlatyPS is required. Install-PSResource Microsoft.PowerShell.PlatyPS (or `Invoke-PSDepend ./requirements.psd1`).'
  }
  Import-Module Microsoft.PowerShell.PlatyPS -ErrorAction Stop

  $semver = Resolve-SemVer
  $moduleBase = Join-Path $Project.Stage $Project.Name ($semver -replace '-.*$', '')
  if (-not (Test-Path $moduleBase)) {
    throw "Staged module not found at $moduleBase; run the Package task first."
  }

  $enUsDir = Join-Path $moduleBase 'en-US'
  if (Test-Path $enUsDir) { Remove-Item $enUsDir -Recurse -Force }
  $null = New-Item -ItemType Directory -Path $enUsDir -Force

  Measure-PlatyPSMarkdown -Path (Join-Path $Project.Docs '*.md') |
    Where-Object FileType -match 'CommandHelp' |
    ForEach-Object FilePath |
    Import-MarkdownCommandHelp |
    Export-MamlCommandHelp -OutputFolder $moduleBase -Force |
    Out-Null

  # Export-MamlCommandHelp nests output as <OutputFolder>/<ModuleName>/<ModuleName>-Help.xml;
  # Get-Help/Update-Help look under a culture-code (en-US) folder instead.
  $generatedXml = Join-Path $moduleBase $Project.Name "$($Project.Name)-Help.xml"
  Move-Item $generatedXml (Join-Path $enUsDir "$($Project.Name)-Help.xml") -Force
  Remove-Item (Join-Path $moduleBase $Project.Name) -Recurse -Force -ErrorAction SilentlyContinue
}

task Verify -Before @('Install', 'Deploy') { }
task Install { }
task Deploy { }

task add_markdig_lib {
  # Fetch pinned Markdig into source/PSMarkdig/bin. `dotnet` optional: shipped bin/markdig/1.6.0 fallback.
  $dotnet = Get-Command 'dotnet' -ErrorAction SilentlyContinue
  if (-not $dotnet) { Write-Warning 'dotnet not installed; using shipped source/PSMarkdig/bin/markdig/1.6.0'; return }
  $dst = Join-Path $Project.ModuleDir 'bin'
  $csproj = Join-Path $Project.ModuleDir 'PSMarkdig.csproj'
  if (Test-Path $csproj) {
    dotnet restore $csproj
    $target = $dst
    $null = New-Item -ItemType Directory -Path $dst -Force
    dotnet publish $csproj -o $target --no-restore
  } else {
    dotnet package download Markdig --version 1.6.0 --output $dst
  }
}

task Clean {
  $cleanDirs = @($Project.Stage, $Project.Artifacts) | ForEach-Object { "$_\*" }
  $cleanFiles = @((Join-Path $Project.ModuleDir 'build.psd1'))
  foreach ($t in ($cleanDirs + $cleanFiles)) { remove $t -ErrorAction SilentlyContinue }
}
task PreClean -Before Clean { }
task PostClean -After Clean { }

task . Validate, Compile, Test, Package, Verify

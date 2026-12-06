#-------------------------------------------------------------------------------
# Invoke-Build script for PSMarkdig (ModuleBuilder packaging)
# Mirrors the ../PowerGit `PowerGit.build.ps1` ModuleBuilder workflow,
# adapted: PSMarkdig is pure PowerShell (no `dotnet publish`), `dotnet-gitversion`
# is replaced with `git describe`, PSDepend is optional, `dotnet` is optional.
#-------------------------------------------------------------------------------

$private:n = (Get-Item $BuildRoot).Name
$script:Project = @{
  Name      = 'PSMarkdig'
  Artifacts = (Join-Path $PSScriptRoot 'out')
  Source    = (Join-Path $PSScriptRoot 'source')
  ModuleDir = (Join-Path $PSScriptRoot 'source' 'PSMarkdig')
  Stage     = (Join-Path $PSScriptRoot 'stage')
  Tests     = (Join-Path $PSScriptRoot 'tests')
  Manifest  = 'PSMarkdig.psd1'
  Module    = 'PSMarkdig.psm1'
  Markdig   = 'bin/markdig/1.6.0/lib/net10.0/Markdig.dll'
}
Remove-Variable 'n' -ErrorAction 'SilentlyContinue'

# --- optional PSDepend bootstrap (PowerGit does this; PSMarkdig does not require it) ---
function Resolve-SemVer {
  # Prefer GitVersion (matches ../PowerGit `dotnet-gitversion`) when `dotnet` + GitVersion are present;
  # otherwise PSMarkdig has no hard `dotnet` requirement -> git tag + commits-since + short SHA (AGENTS.md).
  if (Get-Command 'dotnet-gitversion' -ErrorAction SilentlyContinue) {
    try {
      $gv = dotnet-gitversion | ConvertFrom-Json
      if ($gv.SemVer) { return $gv.SemVer }
    } catch { }
  }

  $sha  = ''
  $desc = ''
  if (Get-Command 'git' -ErrorAction SilentlyContinue) {
    # git is optional; a repo without tags / a safe.directory issue must not hard-fail versioning.
    $desc = git -C $PSScriptRoot describe --tags --match 'v*' --long 2>$null
    if ($LASTEXITCODE -eq 0 -and $desc) {
      return ("$desc".Trim() -replace '^v', '')
    }
    $raw = git -C $PSScriptRoot rev-parse --short HEAD 2>$null
    if ($raw) { $sha = "$raw".Trim() }
  }

  if ($sha) { return "0.1.0-$sha" }
  return '0.1.0'
}
# --- optional PSDepend bootstrap (PowerGit does this; PSMarkdig does not require it) ---
function Resolve-SemVer {
  # Prefer GitVersion (matches ../PowerGit `dotnet-gitversion`) when `dotnet` + GitVersion are present;
  # otherwise PSMarkdig has no hard `dotnet` requirement -> git tag + commits-since + short SHA (AGENTS.md).
  if (Get-Command 'dotnet-gitversion' -ErrorAction SilentlyContinue) {
    try {
      $gv = dotnet-gitversion | ConvertFrom-Json
      if ($gv.SemVer) { return $gv.SemVer }
    } catch { }
  }
  # Version = git tag + commits-since + short SHA  (per AGENTS.md)
  $desc = git -C $PSScriptRoot describe --tags --match 'v*' --long 2>$null
  if ($LASTEXITCODE -eq 0 -and $desc) {
    # v1.2.3-4-gdeadbee -> 1.2.3-4-gdeadbee
    return ($desc.Trim() -replace '^v', '')
  }
  $sha = (git -C $PSScriptRoot rev-parse --short HEAD 2>$null).Trim()
  if ($sha) { return "0.1.0-$sha" }
  return '0.1.0'
}

task Validate {
  # Ensure ModuleBuilder is available (PowerGit would `Install-PSResource PSDepend` + PSDepend).
  if (-not (Get-Module -ListAvailable ModuleBuilder)) {
    throw 'ModuleBuilder is required. Install-PSResource ModuleBuilder  (or run `Invoke-PSDepend requirements.psd1`).'
  }
  foreach ($dir in @('Artifacts', 'Stage')) {
    $dirPath = $Project[$dir]
    if (-not (Test-Path $dirPath)) { $null = New-Item -Path $dirPath -ItemType Directory -Force }
  }
}

# Pure-PowerShell module: nothing to `dotnet publish`. Kept as a no-op hook.
task Compile -Before Test { }

task Test -Before Package {
  # Pester must run against an imported module (runTests.ps1 does the same for source/dev).
  Import-Module (Join-Path $Project.ModuleDir $Project.Manifest) -Force
  Invoke-Pester -Path $Project.Tests -Output Normal
}

task generateBuildConfig -Before Package {
  $modBuilderConfigPath = (Join-Path $Project.ModuleDir 'build.psd1')
  $generatedFileWarning = (@(
    ('#' * 80),
    '## ModuleBuilder Configuration File',
    ('#' * 80),
    '## Do not make changes to this file, it will be overwritten by the build'
    ('#' * 80),
    "## Generated at $(Get-Date -Format 'yyyy.MM.dd HH:mm')"
  ) -join "`n")
  $modBuilderConfig = @{
    OutputDirectory            = '..\..\stage'
    UnversionedOutputDirectory = $false
    CopyPaths                  = @('bin')
    Target                     = 'CleanBuild'
    SemVer                     = Resolve-SemVer
    # PowerShellVersion = '7.6'; CompatiblePSEditions='Core' come from source psd1
    PublicFilter = '*.ps1'
    Suffix       = 'suffix.ps1'
    # IgnoreAlias=$false; Encoding='UTF8'; Prefix; ZeroPadLegacy; Generators; Passthru
  }
  $generatedFileWarning | Set-Content $modBuilderConfigPath
  # Serialize the simple known-shape config manually (no external ConvertTo-Psd dependency).
  $psd = @(
    '@{',
    "    OutputDirectory = '$($modBuilderConfig.OutputDirectory)'",
    "    UnversionedOutputDirectory = `$$($modBuilderConfig.UnversionedOutputDirectory)",
    "    CopyPaths = @('bin')",
    "    Target = '$($modBuilderConfig.Target)'",
    "    SemVer = '$($modBuilderConfig.SemVer)'",
    "    PublicFilter = '$($modBuilderConfig.PublicFilter)'",
    "    Suffix = '$($modBuilderConfig.Suffix)'",
    '}'
  ) -join "`n"
  $psd | Add-Content $modBuilderConfigPath
}

task Package -Before Verify {
  # Honor a committed static build.psd1; otherwise rely on generateBuildConfig output.
  $semver = Resolve-SemVer

  # Prefer `dotnet restore` for NuGet assembly deps (PSMarkdig.csproj) when dotnet is available;
  # otherwise fall back to the shipped bin/markdig/1.6.0 + RequiredAssemblies + CopyPaths.
  $dotnet = Get-Command 'dotnet' -ErrorAction SilentlyContinue
  $csproj = Join-Path $Project.ModuleDir 'PSMarkdig.csproj'
  if ($dotnet -and (Test-Path $csproj)) {
    dotnet restore $csproj
  } else {
    Write-Host 'dotnet not available; using shipped Markdig + shipped bin (no restore).'
  }

  try {
    $result = Build-Module -SourcePath $Project.ModuleDir -SemVer $semver -Passthru
  } catch {
    throw $_
  }
  $manifest = $result.Path
  $moduleBase = $result.ModuleBase

  # RequiredAssemblies: ship Markdig.dll. (PowerGit ships every bin/*.dll; PSMarkdig pins the one.)
  $markdigDll = Join-Path $moduleBase $Project.Markdig
  if (-not (Test-Path $markdigDll)) {
    # ModuleBuilder copies CopyPaths='bin'; fall back to source path check
    $markdigDll = Join-Path $Project.ModuleDir $Project.Markdig
  }
  # RequiredAssemblies: ship Markdig.dll (PowerGit ships every bin/*.dll; PSMarkdig pins the one).
  $requiredAssemblies = @()
  if (Test-Path $markdigDll) {
    $requiredAssemblies = @([System.IO.Path]::GetRelativePath($moduleBase, (Resolve-Path $markdigDll).Path))
  } else {
    Write-Warning "Markdig.dll not found at $markdigDll; leaving RequiredAssemblies from source psd1"
  }

  # Private plumbing stays private in the built module:
  # reset exports to an explicit PUBLIC-only list (source psd1 is '*' for source/dev testing).
  $publicDir = Join-Path $Project.ModuleDir 'public'
  $publicFns = @(Get-ChildItem $publicDir -Recurse -Filter *.ps1 | ForEach-Object { $_.BaseName } | Sort-Object)
  $knownAliases = @('Update-MarkdownFrontMatter', 'Update-FrontMatter')
  try {
    Update-ModuleManifest -Path $manifest `
      -FunctionsToExport $publicFns `
      -AliasesToExport $knownAliases `
      -CmdletsToExport @() `
      -RequiredAssemblies $requiredAssemblies
  } catch {
    throw "Could not finalize manifest`n$_"
  }
}

task Verify -Before @('Install', 'Deploy') { }
task Install { }
task Deploy { }

task add_markdig_lib {
  # Fetch pinned Markdig into source/PSMarkdig/bin.
  # `dotnet` is OPTIONAL: if absent, use the shipped bin/markdig/1.6.0 (RequiredAssemblies + CopyPaths).
  $dotnet = Get-Command 'dotnet' -ErrorAction SilentlyContinue
  if (-not $dotnet) {
    Write-Warning 'dotnet not installed; using shipped source/PSMarkdig/bin/markdig/1.6.0'
    return
  }
  $dst = Join-Path $Project.ModuleDir 'bin'
  $csproj = Join-Path $Project.ModuleDir 'PSMarkdig.csproj'
  if (Test-Path $csproj) {
    # Preferred: restore pinned <PackageReference> from PSMarkdig.csproj.
    dotnet restore $csproj
    $target = Join-Path $dst 'markdig/1.6.0/lib/net10.0'
    $null = New-Item -ItemType Directory -Path $target -Force
    # Publish just to land Markdig.dll in the shipped layout. (netstandard2.0 build also available.)
    dotnet publish $csproj -o $target --no-restore
  } else {
    # Fallback: dotnet package download + manual unpack.
    dotnet package download Markdig --version 1.6.0 --output $dst
  }
}

task Clean {
  $cleanDirs = @($Project.Stage, $Project.Artifacts) | ForEach-Object { "$_\*" }
  $cleanFiles = @((Join-Path $Project.ModuleDir 'build.psd1'))
  foreach ($t in ($cleanDirs + $cleanFiles)) { remove $t }
}
task PreClean -Before Clean { }
task PostClean -After Clean { }

task . Validate, Compile, Test, Package, Verify

using namespace System.Collections
using namespace System.IO
using namespace System.Management.Automation

<#
.SYNOPSIS
  Generic development-mode PowerShell script-module loader.
.DESCRIPTION
  Loads a module for testing WITHOUT a built artifact. Works for any project.
  Dot-sources all `.ps1`, loads all `.psm1`, imports all `.psd1`, in the
  `sourceDirectories`, in alphabetical order, then applies a `LoadOrder.txt`
  override. Registers module-defined `class`/`enum` names as type accelerators
  and removes them on module removal. Optional `prefix.ps1` (before) and
  `suffix.ps1` (after). Optional `formats/` (`*.Formats.ps1xml`) and
  `types/` (`*.Types.ps1xml`). Nothing project-specific; driven by `$PSScriptRoot`.
  ## LOAD ORDER
  If `LoadOrder.txt` exists in the module root, lines list files (relative to this
  file) to load first, in order. Blank lines and `#`-comments are ignored. Remaining
  files load afterward. Paths are `[Path]::GetRelativePath($PSScriptRoot, $file)`.
#>
# SECTION: Header
$private:templateInfo = @{
  Name     = 'Source module template'
  Version  = '0.7.3'
  Modified = '2026-04-09 14:01:56'
}

$private:modulePath = $PSCommandPath
$private:moduleName = ($private:modulePath | Split-Path -Leaf)
# !SECTION: Header

function Register-SourceType {
  # discover `class X` / `enum Y` declared in a source file; register names for accelerator creation
  [CmdletBinding()] param([string]$Path, [ArrayList]$TypesToExport)
  if (-not (Test-Path $Path)) { return }
  $text = Get-Content -Raw -Path $Path
  foreach ($m in [regex]::Matches($text, '(?im)^\s*(?:class|enum)\s+([A-Za-z_]\w*)')) {
    $name = $m.Groups[1].Value
    if ($name -and ($name -notin $TypesToExport)) { [void]$TypesToExport.Add($name) }
  }
  # .psm1 `NameSpace.ClassName` convention: also add leaf-base
  if ($Path -match '\.psm1$') { $leaf = [IO.Path]::GetFileNameWithoutExtension($Path); if ($leaf -notin $TypesToExport) { [void]$TypesToExport.Add($leaf) } }
}

try {
  # SECTION Enable debug if set
  # Save ALL preferences BEFORE changing any, ALWAYS (restored in `finally`).
  $private:acceleratorsAdded = [ArrayList]::new()
  $private:__save_pref = @{
    Debug    = $DebugPreference
    Verbose  = $VerbosePreference
    Progress = $ProgressPreference
  }

  if ($null -ne $env:__PSMODULE_DEBUG) {
    if (($private:moduleName -like $env:__PSMODULE_DEBUG) -or
      ($env:__PSMODULE_DEBUG -eq $true) -or
      ($env:__PSMODULE_DEBUG -like 'all')) {
      $DebugPreference = 'Continue' # "Switch on" Write-Debug messages
    }
  }

  #! if debug was turned on, we need to see it and pass it into this scope
  if ($global:DebugPreference -like 'Continue') {
    $script:DebugPreference = 'Continue'
    @(
      ('=' * 80),
      '= Debugging on ',
      "= Loading $private:moduleName from $private:modulePath",
      ('=' * 80),
      (@('= -- Using',
          $private:templateInfo.Name,
          $private:templateInfo.Version,
          $private:templateInfo.Modified) -join ' '),
      ('=' * 80)
    ) | Write-Debug
  }
  # !SECTION

  # SECTION: Options
  $private:sourceDirectories = @('enum', 'classes', 'private', 'public')

  $private:formatsOptions = @{
    Path = (Join-Path $PSScriptRoot 'formats'); Filter = '*.Formats.ps1xml'; Recurse = $true
  }
  $private:typesOptions = @{
    Path = (Join-Path $PSScriptRoot 'types'); Filter = '*.Types.ps1xml'; Recurse = $true
  }

  $private:prefixFile = (Join-Path $PSScriptRoot 'prefix.ps1')
  $private:suffixFile = (Join-Path $PSScriptRoot 'suffix.ps1')
  $private:loadOrderFile = (Join-Path $PSScriptRoot 'LoadOrder.txt')

  $private:importOptions = @{
    Path = $PSScriptRoot; Filter = '*.ps*1'; Recurse = $true; ErrorAction = 'Stop'
  }
  # !SECTION: Options

  [ArrayList]$private:sourceFiles = $private:sourceDirectories |
    ForEach-Object {
      Write-Debug "Looking for source files in $_"
      $private:importOptions.Path = (Join-Path $PSScriptRoot $_)
      Get-ChildItem @private:importOptions |
        ForEach-Object { [Path]::GetRelativePath($PSScriptRoot, $_) }
    } |
    Sort-Object -Unique

  Write-Debug "$($private:sourceFiles.Count) Source files found"

  # SECTION: Prefix file
  if ($private:prefixFile | Test-Path) {
    Write-Debug "Loading prefix file $private:prefixFile"
    . $private:prefixFile
    [void]$private:sourceFiles.Remove([Path]::GetRelativePath($PSScriptRoot, $private:prefixFile))
  }
  # !SECTION: Prefix file

  # SECTION: Custom Load Order
  if ($private:loadOrderFile | Test-Path) {
    Write-Debug 'Using custom load order'
    try {
      foreach ($line in (Get-Content $private:loadOrderFile)) {
        switch -Regex ($line) {
          '^\s*$' { continue }                 # blank line, skip
          '^\s*#' { continue }                 # comment line, skip (any leading ws, then '#')
          '\.ps1$' {
            $filePath = (Join-Path $PSScriptRoot $line)
            if (Test-Path $filePath) { Write-Debug "Sourcing file $line"; . $filePath }
            [void]$private:sourceFiles.Remove($line); continue
          }
          '\.psm1$' {
            $filePath = (Join-Path $PSScriptRoot $line)
            if (Test-Path $filePath) { Write-Debug "Using the module $line"; [scriptblock]::Create("using module $filePath").Invoke() }
            [void]$private:sourceFiles.Remove($line); continue
          }
          '\.psd1$' {
            $filePath = (Join-Path $PSScriptRoot $line)
            if (Test-Path $filePath) { Write-Debug "Importing manifest $line"; Import-Module $filePath -Global -Force }
            [void]$private:sourceFiles.Remove($line); continue
          }
          default { continue }
        }
      }
    } catch { Write-Error "Custom load order $_" }
  }
  # !SECTION: Custom Load Order

  Write-Debug "$($private:sourceFiles.Count) Source files found"

  # SECTION: Load files
  $private:typesToExport = [ArrayList]::new()
  $private:remainingFiles = @($private:sourceFiles.Clone())
  try {
    :file foreach ($private:file in $private:remainingFiles) {
      $private:currentFile = (Join-Path $PSScriptRoot $private:file)
      if ($private:currentFile -match '\.ps1$') {
        Write-Debug "Sourcing file $private:file"
        . $private:currentFile
        # register any classes/enums declared in this .ps1 (e.g. classes/*.ps1; needed for ModuleBuilder + accelerators)
        Register-SourceType -Path $private:currentFile -TypesToExport $private:typesToExport
      } elseif ($private:file -match '\.psm1$') {
        Write-Debug "Using the module $private:currentFile"
        [scriptblock]::Create((Get-Content $private:currentFile -Raw)).Invoke()   # was `using module`; dot-invoke merges class scope
        Register-SourceType -Path $private:currentFile -TypesToExport $private:typesToExport
      } elseif ($private:currentFile -match '\.psd1$') {
        Write-Debug "Importing manifest $private:currentFile"
        Import-Module $private:currentFile -Global -Force
      } else {
        Write-Debug "Ignoring file $private:file"
        continue file
      }
      [void]$private:sourceFiles.Remove($private:file)
    }
  } catch {
    throw "An error occurred during the processing of file '$private:file':`n$_"
  }
  # !SECTION: Load files

  # SECTION Add Type Accelerators
  $private:typeAcceleratorsClass = [psobject].Assembly.GetType('System.Management.Automation.TypeAccelerators')
  $private:existingTypeAccelerators = $private:typeAcceleratorsClass::Get
  $private:acceleratorsAdded = [ArrayList]::new()

  foreach ($private:typeToExport in @($private:typesToExport | Sort-Object -Unique)) {
    $private:type = $private:typeToExport -as [System.Type]
    if (-not $private:type) {
      throw [System.Management.Automation.ErrorRecord]::new(
        [System.InvalidOperationException]::new("Unable to register type accelerator '$private:typeToExport' - Type '$private:typeToExport' not found."),
        'TypeAcceleratorTypeNotFound', [System.Management.Automation.ErrorCategory]::InvalidOperation, $private:typeToExport)
    }
    if ($private:type.FullName -in $private:existingTypeAccelerators.Keys -or $private:typeToExport -in $private:existingTypeAccelerators.Keys) {
      Write-Warning "Overriding type accelerator '$private:typeToExport' with '$($private:type.FullName)' - Accelerator already exists."
    } else {
      Write-Verbose "Added type accelerator '$private:typeToExport' for '$($private:type.FullName)'."
    }
    $null = $private:typeAcceleratorsClass::Add($private:typeToExport, $private:type)
    [void]$private:acceleratorsAdded.Add($private:typeToExport)
  }
  # !SECTION

  # SECTION: Format files
  if ($private:formatsOptions.Path | Test-Path) {
    foreach ($private:formatFile in (Get-ChildItem @private:formatsOptions)) {
      Write-Debug "Adding Formats from $($private:formatFile.Name)"
      Update-FormatData -AppendPath $private:formatFile.FullName
    }
  }
  # !SECTION: Format files

  # SECTION: Type files
  if ($private:typesOptions.Path | Test-Path) {
    foreach ($private:typeFile in (Get-ChildItem @private:typesOptions)) {
      Write-Debug "Adding types from $($private:typeFile.Name)"
      Update-TypeData -AppendPath $private:typeFile.FullName
    }
  }
  # !SECTION: Type files

  # SECTION: Suffix file (dot-source EXACTLY ONCE)
  if ($private:suffixFile | Test-Path) {
    Write-Debug "Loading suffix file $private:suffixFile"
    . $private:suffixFile
    [void]$private:sourceFiles.Remove([Path]::GetRelativePath($PSScriptRoot, $private:suffixFile))
  }
  # !SECTION: Suffix file
}
finally {
  # Remove any type accelerators we added, when the module is removed. (capture locals for closure)
  $accelNames = @($private:acceleratorsAdded | Where-Object { $_ })
  $accelClass = $private:typeAcceleratorsClass
  if ($null -ne $accelClass -and @($accelNames).Count -gt 0) {
    $onRemove = { foreach ($name in $accelNames) { $null = $accelClass::Remove($name) } }.GetNewClosure()
    $MyInvocation.MyCommand.ScriptBlock.Module.OnRemove = $onRemove
  }

  # Restore preferences saved at start (never $null them out).
  $DebugPreference    = $private:__save_pref.Debug
  $VerbosePreference  = $private:__save_pref.Verbose
  $ProgressPreference = $private:__save_pref.Progress
}


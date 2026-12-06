using namespace System.Collections
using namespace System.Io


<#
.SYNOPSIS
  Generic Development-Mode PowerShell Script Module
.DESCRIPTION
  This module file is intended to be used during development to load all of the
  files in the directories in this module folder.
  By default, The module will "dotsource" all .ps1 files, "use" all .psm1 files,
  and "load" all .psd1 files in the source directories.
  The order of loading is the alphabetical sort that comes from a call to *Get-ChildItem*,
  unless a file named `LoadOrder.txt` is found in the same directory as this file.
  ## LOAD ORDER
  That file should list files, in the desired load order, blank lines and lines starting
  with a '#' are ignored.  Files should be listed as relative to this module file.  Once
  those files are loaded, the loading continues with any other files that were not already
  listed.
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

try {
  # SECTION Enable debug if set
  if ($null -ne $env:__PSMODULE_DEBUG) {
    if (($moduleName -like $env:__PSMODULE_DEBUG) -or
      ($env:__PSMODULE_DEBUG -eq $true) -or
      ($env:__PSMODULE_DEBUG -like 'all')) {
      $DebugPreference = 'Continue' # "Switch on" Write-Debug messages
      $private:__save_pref = @{
        Debug    = $DebugPreference
        Verbose  = $VerbosePreference
        Progress = $ProgressPreference
      }
    }
  }

  #! if debug was turned on, we need to see it and pass it into this scope
  if ($global:DebugPreference -like 'Continue') {
    $script:DebugPreference = 'Continue'
    @(
      ('=' * 80),
      '= Debugging on ',
      "= Loading $private:moduleName from $private:modulePath"
      ('=' * 80)
      (@( '= -- Using',
        $private:templateInfo.Name,
        $private:templateInfo.Version,
        $templateInfo.Modified
      ) -join ' ')
      ('=' * 80)
    ) | Write-Debug
  }
  # !SECTION

  # SECTION: Options

  $private:sourceDirectories = @(
    'enum',
    'classes',
    'private',
    'public'
  )

  $private:formatsOptions = @{
    Path    = (Join-Path $PSScriptRoot 'formats')
    Filter  = '*.Formats.ps1xml'
    Recurse = $true
  }

  $private:typesOptions = @{
    Path    = (Join-Path $PSScriptRoot 'types')
    Filter  = '*.Types.ps1xml'
    Recurse = $true
  }

  $private:prefixFile = (Join-Path $PSScriptRoot 'prefix.ps1')
  $private:suffixFile = (Join-Path $PSScriptRoot 'suffix.ps1')

  $private:importOptions = @{
    Path        = $PSScriptRoot
    Filter      = '*.ps*1'
    Recurse     = $true
    ErrorAction = 'Stop'
  }
  # !SECTION: Options

  [ArrayList]$private:sourceFiles = $private:sourceDirectories |
    ForEach-Object {
      Write-Debug "Looking for source files in $_"
      $private:importOptions.Path = (Join-Path $PSScriptRoot $_)
      Get-ChildItem @private:importOptions |
        ForEach-Object { [Path]::GetRelativePath($PSScriptRoot, $_ ) }
      }

  Write-Debug "$($sourceFiles.Count) Source files found"

  # SECTION: Prefix file
  if ($prefixFile | Test-Path) {
    Write-Debug "Loading prefix file $prefixFile"
    . $prefixFile
    [void]$sourceFiles.Remove([Path]::GetRelativePath($PSScriptRoot, $_))
  }
  # !SECTION: Prefix file

  # SECTION: Custom Load Order
  if (Test-Path "$PSScriptRoot\LoadOrder.txt") {
    Write-Debug 'Using custom load order'
    try {
      foreach ($line in (Get-Content "$PSScriptRoot\LoadOrder.txt")) {
        switch -Regex ($line) {
          # blank line, skip
          '^\s*$' { continue }
          # Comment line, skip
          '^\s*#$' { continue }
          # load these
          '\.ps1$' {
            $filePath = (Join-Path $PSScriptRoot $line)
            if (Test-Path $filePath) {
              Write-Debug "Sourcing file $line"
              . $filePath
              $sourceFiles.Remove($line)
            }
            # TODO: What should we do if the file doesn't exist?
            continue
          }
          # modules get treated special
          '\.psm1$' {
            $filePath = (Join-Path $PSScriptRoot $line)
            if (Test-Path $filePath) {
              Write-Debug "Using the module $line"
              $useBlock = [scriptblock]::Create("using module $filePath")
              $useBlock.Invoke()
            }
            $sourceFiles.Remove($line)
            continue
          }
          # manifest gets loaded
          '\.psd1$' {
            $filePath = (Join-Path $PSScriptRoot $line)
            if (Test-Path $filePath) {
              Write-Debug "Importing manifest $line"
              Import-Module $filePath -Global -Force
            }
            $sourceFiles.Remove($line)
          }
          #unrecognized, skip
          default { continue }
        } ## end switch
      } ## end ForEach

    } catch {
      Write-Error "Custom load order $_"
    }
  }
  # !SECTION: Custom Load Order

  Write-Debug "$($sourceFiles.Count) Source files found"





  # SECTION: Load files
  $private:remainingFiles = $sourceFiles.Clone()
  try {
    :file foreach ($private:file in $remainingFiles) {
      $private:currentFile = (Join-Path $PSScriptRoot $file)
      if ($currentFile -match '\.ps1$') {
        Write-Debug "Sourcing file $file"
        . $currentFile
      } elseif ($file -match '\.psm1$') {
        # NOTE: If you want to add the namespace, name the file `NameSpace.ClassName`
        if ($null -eq $typesToExport) { $typesToExport = [ArrayList]::new() }
        Write-Debug "Using the module $currentFile"
        $typeName = $currentFile | Split-Path -LeafBase
        Write-Debug "Sourcing file $file"
        $sb = [scriptblock]::Create((Get-Content $currentFile -Raw))
        . $sb
        $null = $typesToExport.Add($typeName)
      } elseif ($currentFile -match '\.psd1$') {
        Write-Debug "Importing manifest $currentFile"
        Import-Module $currentFile -Global -Force
      } else {
        Write-Debug "Ignoring file $file"
        continue file
      }
      $null = $sourceFiles.Remove($file)
    }
  } catch {
    throw "An error occurred during the processing of file '$file':`n$_"
  }
  # register module-defined classes (.ps1 in classes/) as type accelerators
  if ($null -eq $typesToExport) { $typesToExport = [ArrayList]::new() }
  if ($null -ne ('MarkdigDocument' -as [System.Type])) { [void]$typesToExport.Add('MarkdigDocument') }

  # !SECTION: Load files

  # SECTION Add Type Accelerators
  # Get the internal TypeAccelerators class to use its static methods.
  if ($typesToExport.Count -gt 0) {
    $typeAcceleratorsClass = [psobject].Assembly.GetType(
      'System.Management.Automation.TypeAccelerators'
    )
    $existingTypeAccelerators = $typeAcceleratorsClass::Get

    foreach ($typeToExport in  $typesToExport) {
      $type = $typeToExport -as [System.Type]
      if (-not $type) {
        $Message = @(
          "Unable to register type accelerator '$typeToExport'"
          "Type '$typeToExport' not found."
        ) -join ' - '

        throw [System.Management.Automation.ErrorRecord]::new(
          [System.InvalidOperationException]::new($Message),
          'TypeAcceleratorTypeNotFound',
          [System.Management.Automation.ErrorCategory]::InvalidOperation,
          $typeToExport
        )
      } else {
        if ($fullTypeToExport -in $existingTypeAccelerators.Keys) {
          $Message = @(
            "Overriding type accelerator '$($typeToExport)' with '$($type.FullName)'"
            'Accelerator already exists.'
          ) -join ' - '

          Write-Warning -Message $Message
        } else {
          Write-Verbose -Message "Added type accelerator '$($typeToExport)' for '$($Type.FullName)'."
        }
        $null = $TypeAcceleratorsClass::Add($typeToExport, $type)
      }
    }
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
      Update-TypeData -AppendPath $private:typeFile
    }
  }
  # !SECTION: Type files

  # SECTION: Suffix file
  if ($private:suffixFile | Test-Path) {
    Write-Debug "Loading suffix file $private:suffixFile"
    . $private:suffixFile
    Write-Debug "Loading prefix file $suffixFile"
    . $suffixFile
    [void]$sourceFiles.Remove([Path]::GetRelativePath($PSScriptRoot, $suffixFile))
  }
  # !SECTION: Suffix file

}

finally {
  # Remove type accelerators when the module is removed.
  if ($typesToExport.Count -gt 0) {
    $MyInvocation.MyCommand.ScriptBlock.Module.OnRemove = {
      foreach ($private:typeName in $typesToExport) {
        $null = $TypeAcceleratorsClass::Remove($typeToExport)
      }
    }.GetNewClosure()
  }

  $DebugPreference = $private:__save_pref.Debug
  $VerbosePreference = $private:__save_pref.Verbose
  $ProgressPreference = $private:__save_pref.Progress
}

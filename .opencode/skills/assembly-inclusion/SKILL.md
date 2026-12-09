---
name: Assembly Inclusion
description: |
 Add or update a .NET assembly dependency (NuGet package) to a PowerShell module built with
 ModuleBuilder, mirroring the pattern used across sibling projects such as PSMarkdig and PowerGit.
 dotnet restore/publish, CopyPaths, RequiredAssemblies, Directory.build.props, shipped-DLL fallback.
---

# Assembly Inclusion (ModuleBuilder + dotnet)

Use this when adding/updating a **.NET assembly dependency** to a PowerShell module project, or
reproducing this pattern in a sibling project. The module itself is typically **pure PowerShell**; `dotnet`
is used **only at build time**, and can be made **optional locally** with a **shipped-DLL fallback**.

## Source of truth

- **`<ModuleDir>/<ModuleName>.csproj`**: `<PackageReference Include="<PackageName>" Version="<x.y.z>" />`,
  target framework (e.g. `net10.0`), `Release`, `CopyLocalLockFileAssemblies`,
  `EnableDefaultCompileItems=false`, `IsPackable=false`, output-control props (`DebugSymbols=false`,
  `DebugType=none`, `GenerateDependencyFile=false`, `AppendTargetFrameworkToOutputPath=false`,
  `AppendRuntimeIdentifierToOutputPath=false`, `GenerateAssemblyInfo=false`,
  `GenerateTargetFrameworkAttribute=false`). If the module has no C# of its own, this `.csproj` exists only
  to **restore/publish** NuGet assemblies, not to compile anything.
- **`Directory.build.props`** (repo root, shared layout across sibling projects): `RootDirectory`,
  `SourceDirectory=source/<ModuleName>`, `ArtifactDirectory=out/<ModuleName>`,
  **`BaseIntermediateOutputPath=out/<ModuleName>` (moves `obj/` OUT of `source/`)**, `OutDir=source/
  <ModuleName>/bin`, `PublishDir=$(OutDir)`.
- **ModuleBuilder `build.psd1`**: `CopyPaths`, `SourceDirectories`, `Target=CleanBuild`, `SemVer`, `Suffix`,
  `PublicFilter`.

## Acquire the assembly (choose; dotnet optional)

1. **Shipped/tracked (no-dotnet fallback):** keep `source/<ModuleName>/bin/<AssemblyName>.dll` committed;
   `RequiredAssemblies` points at it. Works for source testing + `Invoke-Build Package` without `dotnet`.
2. **`dotnet restore`** the `.csproj`. `dotnet restore` does NOT itself produce
   `bin/<AssemblyName>.dll`.
3. **`dotnet publish`** -> `source/<ModuleName>/bin`. `dotnet publish -o bin` -> flat `bin/*.dll`. (Some
   sibling projects, e.g. PowerGit, use this.) A build task like `add_<assembly>_lib` (in `.build.ps1`) can
   do `dotnet restore` + `dotnet publish -o bin`, else `dotnet package download <PackageName> --version
   <x.y.z>`, else **ship already**-committed DLLs. Guard any such step on `Get-Command dotnet`.
4. **`.build.ps1` `Package`** should prefer `dotnet restore` when `dotnet` + `.csproj` are both present,
   else fall back to the shipped `bin` directory.

## Wire into ModuleBuilder

- **`CopyPaths`** -> copy the `bin` dir (or just the dll) into output, e.g. `CopyPaths = @('bin')`.
  (Copying `bin/<name>/<ver>` copies the *leaf*; and `Update-ModuleManifest` *validates*
  `RequiredAssemblies`, so `CopyPaths` + `RequiredAssemblies` + source `RequiredAssemblies` must agree.)
- **`RequiredAssemblies`** in `<ModuleName>.psd1`: `@('bin/<AssemblyName>.dll')`. PowerShell does **NOT**
  `dotnet restore` at runtime; the **built module ships the DLL**.
- **`Package` task** (mirror a sibling project's `.Package` task if one exists): `Build-Module`,
  `$assemblyDir=<moduleBase>/bin`, `Get-ChildItem bin/*.dll` `Resolve-Path -Relative -RelativeBasePath`,
  `Update-ModuleManifest -RequiredAssemblies`. Reset explicit public-only `FunctionsToExport`,
  `CmdletsToExport=@()`, `AliasesToExport` here too if the module does that.
- **Load once.** `RequiredAssemblies` only (don't also `Assembly::Load`); watch assembly-name casing; pin
  the version; set `PowerShellVersion`/`CompatiblePSEditions`/target framework to match the rest of the
  project's manifest.

## Watch for competing/bundled versions

Check whether PowerShell itself, or another loaded module, already ships a different (e.g. signed vs.
unsigned, or differently-versioned) build of the same assembly name. If so, beware .NET type identity: use
short type names + `using namespace`, not fully-qualified type names; a fully-qualified type reference can
silently resolve to the *other* loaded copy, and `-is` checks can come back `$false` unexpectedly.

## Generated output (ignore in git)

`stage/`, `out/`, `obj/`, `source/*/bin/*`, `.devcontainer-lock.json`, `.nupkg`, etc.
`Directory.build.props` moves `obj` to `out/`. `.gitignore`: typically ignore `bin/*` but track the one
committed fallback DLL (e.g. `source/<ModuleName>/bin/<AssemblyName>.dll`) if using the shipped-DLL
fallback.

## Devcontainer / CI parity

`.devcontainer` with the matching `dotnet` version + `powershell`, `postCreateCommand` running a setup
script that does `dotnet restore`; CI using `actions/setup-dotnet` at the same version, then restore, then
`Invoke-Build`. Keep `dotnet` optional locally via the shipped-DLL fallback described above. See
`.build.ps1`, `source/<ModuleName>/<ModuleName>.csproj`, `Directory.build.props`, `.gitignore` for the
concrete values in this project.

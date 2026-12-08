---
name: Assembly Inclusion
description: |
 Add or update a .NET assembly dependency (NuGet package) to a PowerShell module built with
 ModuleBuilder - PSMarkdig pattern mirroring ../PowerGit (e.g. Markdig). dotnet restore/publish,
 CopyPaths, RequiredAssemblies, Directory.build.props, shipped-DLL fallback.
---

# Assembly Inclusion (PSMarkdig / ModuleBuilder + dotnet)

Use this when adding/updating a **.NET assembly dependency** to PSMarkdig (the current one is
**Markdig 1.6.0**), or reproducing it in a sibling project. The module is **pure PowerShell**; `dotnet` is
used **only at build time**, and is **optional** locally with a **shipped-DLL fallback**.

## Source of truth

- **`<ModuleDir>/PSMarkdig.csproj`**: `<PackageReference Include="Markdig" Version="1.6.0" />`, `net10.0`,
  `Release`, `CopyLocalLockFileAssemblies`, `EnableDefaultCompileItems=false`, `IsPackable=false`,
  output-control props (`DebugSymbols=false`, `DebugType=none`, `GenerateDependencyFile=false`,
  `AppendTargetFrameworkToOutputPath=false`, `AppendRuntimeIdentifierToOutputPath=false`,
  `GenerateAssemblyInfo=false`, `GenerateTargetFrameworkAttribute=false`). PSMarkdig has no C#; the project
  only **restores/publishes** NuGet assemblies.
- **`Directory.build.props`** (repo root, mirrors `../PowerGit`): `RootDirectory`,
  `SourceDirectory=source/<Name>`, `ArtifactDirectory=out/<Name>`,
  **`BaseIntermediateOutputPath=out/<Name>` (moves `obj/` OUT of `source/`)**, `OutDir=source/<Name>/bin`,
  `PublishDir=$(OutDir)`.
- **ModuleBuilder `build.psd1`**: `CopyPaths`, `SourceDirectories`, `Target=CleanBuild`, `SemVer`, `Suffix`,
  `PublicFilter`.

## Acquire the assembly (choose; dotnet optional)

1. **Shipped/tracked (no-dotnet fallback):** keep `source/PSMarkdig/bin/Markdig.dll` committed;
   `RequiredAssemblies` points at it. Works for source testing + `Invoke-Build Package` without `dotnet`.
2. **`dotnet restore`** `PSMarkdig.csproj`. `dotnet restore` does NOT itself produce `bin/Markdig.dll`.
3. **`dotnet publish`** -> `source/PSMarkdig/bin`. `dotnet publish -o bin`.→flat `bin/*.dll`. (`PowerGit`
   uses this.) `add_markdig_lib` (`.build.ps1`) does `dotnet restore` + `dotnet publish -o bin`, else
   `dotnet package download Markdig --version 1.6.0`, else **ships already**. `dotnet`-guarded
   (`Get-Command dotnet`).
4. **`.build.ps1` `Package`** prefers `dotnet restore` when `dotnet` + `.csproj`, else shipped `bin`.

## Wire into ModuleBuilder

- **`CopyPaths`** -> copy the `bin` dir (or just the dll) into output. PSMarkdig uses
  `CopyPaths = @('bin')`. (Copying `bin/<name>/<ver>` copies the *leaf*; and `Update-ModuleManifest`
  *validates* `RequiredAssemblies`, so `CopyPaths` + `RequiredAssemblies` + source `RequiredAssemblies` must
  agree.)
- **`RequiredAssemblies`** in `PSMarkdig.psd1`: `@('bin/Markdig.dll')`. PowerShell does **NOT**
  `dotnet restore` at runtime; the **built module ships `Markdig.dll`**.
- **`Package` (mirror `../PowerGit.Package`)**: `Build-Module`, `$assemblyDir=<moduleBase>/bin`,
  `Get-ChildItem bin/*.dll` `Resolve-Path -Relative -RelativeBasePath`,
  `Update-ModuleManifest -RequiredAssemblies`. PSMarkdig resets explicit public-only `FunctionsToExport`,
  `CmdletsToExport=@()`, `AliasesToExport`.
- **Load once.** `RequiredAssemblies` only (don't also `Assembly::Load`); `Markdig.dll` casing; pinned
  version; `PowerShellVersion=7.6`, `CompatiblePSEditions=@('Core')`, `net10.0`.

## Not PowerShell's bundled Markdig

PowerShell 7.6 ships **`Markdig.Signed 0.44.0`**. PSMarkdig needs **unsigned `Markdig 1.6.0`**. Beware .NET
type identity: use short type names + `using namespace`, not fully-qualified `[Markdig.X]`;
`[Markdig.Syntax.MarkdownObject]` may resolve to `Markdig.Signed`; `-is` can be `$false`.

## Generated output (ignore in git)

`stage/`, `out/`, `obj/`, `source/*/bin/*`, `.devcontainer-lock.json`, `.nupkg`, etc.
`Directory.build.props` moves `obj` to `out/`. `.gitignore`: ignore `bin/*` but track
`source/PSMarkdig/bin/Markdig.dll`.

## Devcontainer / CI parity

`.devcontainer` `dotnet:10.0` + `powershell`, `postCreateCommand` `setup.ps1`, `dotnet restore`; CI
`actions/setup-dotnet` `10.0.x`, restore, `Invoke-Build`. `dotnet` optional locally via shipped
`bin/Markdig.dll`. See `.build.ps1`, `source/PSMarkdig/PSMarkdig.csproj`, `Directory.build.props`,
`.gitignore`.

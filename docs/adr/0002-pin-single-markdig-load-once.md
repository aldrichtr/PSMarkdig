# 0002. Pin single Markdig 1.6.0; load once; coexist with `Markdig.Signed`; short names; `net10.0`; PowerShell 7.6 Core

- Status: Accepted
- Date: 2026-12-06

## Context

PowerShell already ships **`Markdig.Signed 0.44.0`** (`Microsoft.PowerShell.MarkdownRender`, `Show-Markdown`,
`ConvertFrom-Markdown`). PSMarkdig wants a **latest, pinned** engine. Loading two Markdigs / loading twice causes
type-identity mismatches and `Ambiguous type` errors. Module used to have `RequiredAssemblies` **and**
`Import-DependentLibrary`. 

## Decision

- **Single `Markdig 1.6.0`, unsigned, pinned.** Not `Markdig.Signed`. `Markdig` (not `Markdig.Signed`) assembly;
  `Markdig.dll`; **`net10.0`.** Package via `PackageReference` + `dotnet restore`/`publish`/`package download`;
  `CopyPaths=@('bin')`; `Directory.build.props`; `bin/Markdig.dll`; **shipped-DLL fallback**. See
  [assembly-inclusion skill](../../.opencode/skills/assembly-inclusion/SKILL.md), [ADR-0010](0010-modulebuilder-packaging-and-versioning.md).
- **Load once.** `RequiredAssemblies=@('bin/Markdig.dll')` in `PSMarkdig.psd1` **only**; no `Import-DependentLibrary`
  call in `suffix.ps1`. 
- **PowerShell 7.6, `CompatiblePSEditions=@('Core')`.** `net10.0` Markdig needs .NET 10. 
- **Coexist with `Markdig.Signed 0.44.0`.** Our `Markdig.*` vs `Markdig.Signed`.*; `[MarkdownDocument]`/
  `using namespace`, **not** FQ `[Markdig.X]`; **not** `[Markdig.MarkdownDocument]`. 
- **Private `ConvertTo-MarkdigObject`.** 

## Consequences

- `Write-MarkdownElement -AsVT100Encoded` can't use PowerShell's `VT100Renderer` (`Markdig.Signed`) → removed
  ([ADR-0009](0009-remove-vt100-plan-extension.md)). 
- `$result.Ast` type `Markdig.Syntax.MarkdownDocument` (not `Markdig.Signed...`). 
- `$null`/`@()`. careful `MarkdownDocument : IEnumerable`. 
- Private `Import-DependentLibrary.ps1` + tests still exist, **unused**; remove-or-keep open. 
- `MarkdownExtensionInfo` `PSTypeName` (`Get-MarkdigExtension`) separate from `-Extensions` contract. 

## Notes

`Markdig.Syntax.MarkdownDocument` under signed vs unsigned; `Markdig.Signed` after `Show-Markdown`. 
`RequiredModules` separate ([ADR-0010](0010-modulebuilder-packaging-and-versioning.md)). `Mathmatics`→`Mathematics`.

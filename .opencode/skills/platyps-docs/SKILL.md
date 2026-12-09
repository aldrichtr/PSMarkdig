---
name: PlatyPS Docs
description: |
 Regenerate PSMarkdig's platyPS command-help markdown (docs/PSMarkdig/*.md + PSMarkdig.md) from
 comment-based help, and/or compile it to MAML via the buildPlatyPSDocs Invoke-Build task.
 Microsoft.PowerShell.PlatyPS bug workarounds (missing .DESCRIPTION crash, alias CommandInfo failure,
 untyped CommandHelp, nested output folders). Use whenever a public function is added, renamed, removed,
 or has its comment-based help edited, or when docs/PSMarkdig is stale, or when diagnosing a
 New-MarkdownCommandHelp/Export-MarkdownCommandHelp/Export-MamlCommandHelp failure.
---

# PlatyPS Docs (PSMarkdig)

Regenerates `docs/PSMarkdig/*.md` (one file per public function + `PSMarkdig.md`, the module page) from
comment-based help via `Microsoft.PowerShell.PlatyPS`. There is **no build task for this direction** (source
help -> markdown) - it's a manual step done whenever the public function surface changes. The **other**
direction (`docs/PSMarkdig/*.md` -> MAML updatable help) *is* automated: `.build.ps1`'s `buildPlatyPSDocs`
task runs `-After Package` in the default chain.

Run this after adding, renaming, or removing a public function, or editing any public function's
comment-based help - otherwise `docs/PSMarkdig/*.md` silently goes stale (nothing fails CI; the
`PlatyPSDocs.Tests.ps1` test only checks that what's *already there* is schema-valid, not that it's
*current*).

## Prerequisites

- `Microsoft.PowerShell.PlatyPS` installed (`Install-PSResource Microsoft.PowerShell.PlatyPS`).
- A **staged** build of the module (`Invoke-Build -File .build.ps1 Package`, or the full default chain). Use
  the **staged** module (`stage/PSMarkdig/<version>/PSMarkdig.psd1`), never the source/dev manifest
  (`source/PSMarkdig/PSMarkdig.psd1`) - the source manifest uses `FunctionsToExport='*'` /
  `AliasesToExport='*'`, which pulls in private Markdig plumbing and raw alias `CommandInfo` objects that
  break generation (see Known pitfalls below). The staged manifest has the correct explicit
  public-functions-only export list.

## Known pitfalls (why this isn't a one-liner)

1. **Missing `.DESCRIPTION` crashes generation.** A function with `.SYNOPSIS` and/or `.EXAMPLE` in its
   comment-based help but **no `.DESCRIPTION`** block makes `New-MarkdownCommandHelp`/`New-CommandHelp`
   throw `The best overloaded method match for 'string.IsNullOrEmpty(string)' has some invalid arguments`
   for *that one function* - a genuine PlatyPS bug, not a PSMarkdig problem. Fix: add any `.DESCRIPTION`
   block (even one line) to the offending function(s). Find candidates with:

   ```powershell
   Get-ChildItem source/PSMarkdig/public -Recurse -Filter *.ps1 | Where-Object {
     (Get-Content $_.FullName -Raw) -notmatch '\.DESCRIPTION'
   }
   ```

   A function missing `.DESCRIPTION` but *also* missing `.EXAMPLE` doesn't crash generation outright, but
   still leaves a `{{ Fill in the Synopsis }}` placeholder in the generated doc even when `.SYNOPSIS` is
   present - so fix every hit from the search above, not just ones that currently crash.

2. **`-CommandInfo` fails on aliases.** `New-MarkdownCommandHelp -CommandInfo (Get-Command <alias>)` (or any
   per-command loop over `Get-Command -Module <mod>`, which includes `CommandType -eq 'Alias'` entries)
   throws `Operation is not valid due to the current state of the object.` for every alias. Workaround: loop
   only over `$mod.ExportedFunctions.Keys` (never `Get-Command -Module`), and supply each function's
   `[Alias(...)]` names manually (see the generation script below) - PlatyPS can't resolve function-level
   aliases from `CommandInfo` the way `Get-Command` does, and bulk `-ModuleInfo` mode silently drops them
   too.

3. **`Aliases`/`RelatedLinks` left as literal placeholders.** Without intervention, generated docs contain
   `{{Insert list of aliases}}` even for commands with real aliases, and
   `{{ Fill in the related links here }}` always (platyPS has no way to infer `.LINK` targets). Fix the
   aliases one by setting `$commandHelp.Aliases` explicitly (a writable `string` property) to either the
   comma-joined alias list or the literal string `'None'` before exporting - `'None'` renders as "This
   command does not have any aliases," `{{...}}` renders as the unresolved placeholder. Related links are
   left as-is; that's expected and doesn't fail `Test-MarkdownCommandHelp`.

4. **In-memory `CommandHelp` from bulk mode is untyped.**
   `New-MarkdownCommandHelp -ModuleInfo $mod -OutputFolder $dir` (bulk mode, used instead of per-command
   `-CommandInfo` loops to dodge pitfall 2) returns an in-memory array that deserializes as
   `System.Object[]`, not typed `CommandHelp[]`. Passing it straight into
   `New-MarkdownModuleFile -CommandHelp $help` throws
   `Cannot convert ... to type 'Microsoft.PowerShell.PlatyPS.Model.CommandHelp'`. The per-command loop below
   (`New-CommandHelp -CommandInfo`, not bulk `-ModuleInfo`) avoids this because its output stays properly
   typed - use it instead of bulk mode, specifically so the aliases fix (pitfall 3) and clean module-file
   generation both work.

5. **Nested output folders.** `Export-MarkdownCommandHelp -OutputFolder $dir` and
   `New-MarkdownModuleFile -OutputFolder $dir` both write into `$dir/<ModuleName>/...`, not flat into
   `$dir`; `docs/PSMarkdig/*.md` is expected flat (per `docs/Agents/project-structure.md`), so flatten by
   moving `*.md` out of the nested `<ModuleName>` subfolder and removing it.
   `Export-MamlCommandHelp -OutputFolder $dir` (used by `buildPlatyPSDocs`, the *other* direction) does the
   same nesting; `buildPlatyPSDocs` already handles that case.

## Regenerate docs/PSMarkdig/*.md

```powershell
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.PowerShell.PlatyPS -ErrorAction Stop
Import-Module <repoRoot>\stage\PSMarkdig\<version>\PSMarkdig.psd1 -Force   # staged module, not source

$mod = Get-Module PSMarkdig
$outDir = '<repoRoot>\docs\PSMarkdig'

Get-ChildItem $outDir -Filter '*.md' -ErrorAction SilentlyContinue | Remove-Item -Force

# Function-level [Alias(...)] names, by function name - read from source (grep 'Alias(' under
# source/PSMarkdig/public) and keep this map in sync when aliases change; PlatyPS can't resolve them itself.
$aliasMap = @{
  'Add-MarkdownHeadingBlock'            = @('Add-MarkdownHeading')
  'ConvertFrom-MarkdownHeadingBlock'    = @('Format-HeadingText')
  'Remove-MarkdownHeadingBlock'         = @('Remove-MarkdownHeading')
  'Select-MarkdownHeadingBlock'         = @('Select-MarkdownHeading')
  'Update-MarkdownYamlFrontMatterBlock' = @('Update-MarkdownFrontMatter', 'Update-FrontMatter')
}

$help = foreach ($name in ($mod.ExportedFunctions.Keys | Sort-Object)) {
  $ci = Get-Command $name
  $commandHelp = New-CommandHelp -CommandInfo $ci
  $commandHelp.Aliases = if ($aliasMap.ContainsKey($name)) { $aliasMap[$name] -join ', ' } else { 'None' }
  $commandHelp
}

$help | Export-MarkdownCommandHelp -OutputFolder $outDir -Force | Out-Null

# Flatten the <outDir>/PSMarkdig nesting (pitfall 5).
$nested = Join-Path $outDir 'PSMarkdig'
if (Test-Path $nested) {
  Get-ChildItem $nested -Filter '*.md' | Move-Item -Destination $outDir -Force
  Remove-Item $nested -Recurse -Force
}

New-MarkdownModuleFile -CommandHelp $help -OutputFolder $outDir -Force | Out-Null
if (Test-Path $nested) {
  Get-ChildItem $nested -Filter '*.md' | Move-Item -Destination $outDir -Force
  Remove-Item $nested -Recurse -Force
}
```

Then validate before committing:

```powershell
Get-ChildItem docs/PSMarkdig/*.md | Where-Object Name -ne 'PSMarkdig.md' | ForEach-Object {
  if (-not (Test-MarkdownCommandHelp -Path $_.FullName)) { Write-Warning "FAIL: $($_.Name)" }
}
```

`Test-MarkdownCommandHelp` must be called **one file at a time** - passing a `string[]`/pipeline of many
paths returns a single aggregated result, not a 1:1 per-file mapping.

## Compile to MAML help (automated - don't do this by hand)

This direction already has a build task: `Invoke-Build -File .build.ps1 buildPlatyPSDocs` (or just run the
default chain; it fires `-After Package`). It follows platyPS's documented Step-4 pattern:

```powershell
Measure-PlatyPSMarkdown -Path docs/PSMarkdig/*.md |
  Where-Object FileType -match 'CommandHelp' |
  ForEach-Object FilePath |
  Import-MarkdownCommandHelp |
  Export-MamlCommandHelp -OutputFolder <stagedModuleBase> -Force
```

...then moves the generated `<stagedModuleBase>/PSMarkdig/PSMarkdig-Help.xml` into
`<stagedModuleBase>/en-US/PSMarkdig-Help.xml` (the nesting from pitfall 5; `en-US` is the culture-code
folder `Get-Help`/`Update-Help` expect). Only touch this step directly if you're changing the task itself or
diagnosing a `buildPlatyPSDocs` failure - normal doc updates only need the regeneration step above.

## Don't

- Don't run generation against `source/PSMarkdig/PSMarkdig.psd1` (dev manifest) - it exports private
  plumbing and raw aliases, hitting pitfall 2 immediately.
- Don't use `-ModuleInfo` bulk mode if you need working aliases or a clean `New-MarkdownModuleFile` input -
  use the per-command `New-CommandHelp -CommandInfo` loop above instead (pitfall 4).
- Don't "fix" the generated `.md` files' `rumdl check` findings (MD013/MD025/MD040/etc.) - they follow
  platyPS's own schema, not this repo's prose conventions; reformatting risks breaking
  `Test-MarkdownCommandHelp`. Only lint hand-authored docs (`ROADMAP.md`, `CHANGELOG.md`, ADRs).
- Don't leave `{{Insert list of aliases}}`/`{{ Fill in the Description }}` placeholders if the real value is
  knowable (alias list, synopsis) - fix the source `.DESCRIPTION`/alias map instead of hand-editing the
  generated markdown, so the next regeneration doesn't silently lose the fix.

## See also

- `docs/Agents/project-structure.md` - `docs/PSMarkdig/` layout (flat, no module-name subfolder).
- `.build.ps1` - `Package` (staged module), `buildPlatyPSDocs` (-After Package).
- `tests/PSMarkdig/PlatyPSDocs.Tests.ps1` - schema validation, not staleness detection.

---
title: Project Roadmap for PSMarkdig
id: b1cbdd81-4e77-4147-a0d8-334e5530f0e9
---

> **Last reconciled:** 2026-12-06, on `main`, tests **174 passed / 0 failed / 1 skipped** (`runTests.ps1`).
> This roadmap was reconciled against the source tree (not just commit messages). **Architecture decisions are
> recorded as ADRs in [docs/adr/](adr/README.md).** Where the original "Review findings (2026-10-07)" said
> something that is now true, it's marked `[x]`; where a stated detail is now wrong, it's corrected.

## Overview

In general, the plan for this project is to create a project scaffold (source module import, unit tests,
build scripts, etc.), a parser component, a basic writer, and the document object. Once those are in place,
add functions for managing each type in the AST such as Headings, ListItems, etc.

- [x] Project initialization (git repo, readme, license, etc.)
- [x] Wrap `Markdig` parser, pipeline, and context
- [x] Parse markdown from a file or the pipeline into an Object with parse details and the AST
- [x] Iterate over the AST (create a base Select-Element function)
- [x] Manage parser extensions
- [x] A basic markdown writer (write back out to markdown, no transformations)
  - `Write-MarkdownElement` renders to a string; `Export-Markdown` writes back to a file
    (see [Write-back](#write-back))

That provides a stable set of functions to be able to create tests with, and prove functionality. Next,
Add functionality for managing each type of markdown element that the markdig library ships with.

> [!Note]- Custom extensions
>
> After the core elements are supported, add custom markdig extensions to support common markdown features
> such as *wikilinks*, *tags*, etc.

## Current state (2026-12-06)

- **Module.** PowerShell module `PSMarkdig`, `PowerShellVersion='7.6'`, `CompatiblePSEditions=@('Core')`,
  source layout `source/PSMarkdig`, one function per `.ps1`, `classes/MarkdigDocument.ps1`, `prefix`/`suffix`,
  dev loader `PSMarkdig.psm1`, ModuleBuilder `source/PSMarkdig/build.psd1` + `.build.ps1`.
- **Engine.** `[Markdig.Syntax.MarkdownDocument]` + `[Markdig.MarkdownPipeline]` + `[Markdig.Parsers.MarkdownParserContext]`
  wrapped by `MarkdigDocument`. **Single pinned Markdig 1.6.0** (unsigned); `net10.0`; loaded once via
  `RequiredAssemblies=@('bin/Markdig.dll')`. Coexists with PowerShell's `Markdig.Signed`. See
  [ADR-0001](adr/0001-wrap-markdig.md), [ADR-0002](adr/0002-pin-single-markdig-load-once.md).
- **`MarkdigDocument`.** Minimal wrapper: `Ast`, `Pipeline`, `Context`, `Path`, `Encoding`. **Removed:**
  `LineEnding`, `Modified`/`MarkModified`, `Extensions`, `ParsedAt`, `Metadata`. Line endings tracked by
  Markdig (`NewLine`/trivia); `Pipeline.Extensions`; `Get-MarkdownLineEnding`. See
  [ADR-0003](adr/0003-minimal-markdigdocument.md), [ADR-0005](adr/0005-line-endings.md).
- **Parsing.** `Import-Markdown` (`-Content`/`-Path`, `[string[]]`, `AddRange`, `-Extensions`,
  `-IgnoreTrivia`, `-DebugParser`/`-LogPath`); private `ConvertTo-MarkdigObject`. 
- **Extensions.** `-Extensions` `[string[]]` Markdig **shortcodes**; `+`-joined; `'advanced+yaml'`, `'pipetables','yaml'`;
  opinionated default "all on" list. See [ADR-0004](adr/0004-extensions-as-markdig-shortcodes.md).
- **Writing.** `Write-MarkdownElement` (Markdig roundtrip renderer + `YamlFrontMatterRoundtripRenderer`;
  `-RenderLinkReferences`; **VT100 removed**) and **`Export-Markdown`** write-back. `Export-*`=file, `Write-*`=pipeline.
  See [ADR-0007](adr/0007-verb-and-naming-conventions.md), [ADR-0009](adr/0009-remove-vt100-plan-extension.md).
- **Elements.** `Select-MarkdownHeading`, `Add-MarkdownHeading`, `Set-MarkdownHeading`, `Remove-MarkdownHeading`,
  `Format-HeadingText`, `Select-FencedCodeBlock`, `Select-MarkdownYamlFrontMatterBlock`,
  `ConvertFrom-MarkdownYamlFrontMatterBlock`, `Set-MarkdownYamlFrontMatterBlock`, `Update-MarkdownYamlFrontMatterBlock`,
  `Remove-MarkdownYamlFrontMatterBlock`, `Export-Markdown`, `Write-MarkdownElement`, `Import-Markdown`.
- **Conventions.** `AGENTS.md`: approved verbs; `<Verb>-Markdown<MarkdigObjectName>`; one fn/file; shortening
  aliases; **no `*-Markdig*` in `public/`**; plumbing private; explicit public-only exports in built module;
  `Set-*` vs `Update-*`. See [ADR-0007](adr/0007-verb-and-naming-conventions.md).
- **Packaging.** Trunk-based; `feat/`+`fix/<slug>` minimum; PR-only; **merge commit**; Conventional Commits;
  **SemVer from git tag** `vX.Y.Z` (`git describe --tags --match 'v*' --long`; `ModuleVersion` not hand-edited);
  `RequiredModules` pinned (`Configuration 1.6.0`, `Metadata 1.5.7`, `Yayaml 0.8.0`); `CopyPaths=@('bin')`;
  `Directory.build.props`; shipped-DLL fallback; `dotnet` optional locally, required in CI/release; `.devcontainer`;
  `CHANGELOG.md`; `stage/`,`out/`,`obj`,`bin` ignored. See [ADR-0010](adr/0010-modulebuilder-packaging-and-versioning.md).
- **`assembly-inclusion`** OpenCode skill for adding NuGet assemblies. 
- **Git.** `main`, PRs **#20–#28** merged; `docs/TURNOVER.md`; pre-existing `stash@{0}`.

## Review findings — reconciled

### Bugs

- [x] `-Extensions` shape agreed. `[string[]]` Markdig shortcodes everywhere; no `[PSTypeName('PSMarkdig.MarkdownExtensionInfo')]`;
      `+`-joined. **Correction:** README uses `-Extensions`, not `-Extension`. **Caveat:** private `Get-MarkdigExtension`
      still *emits* `PSMarkdig.MarkdownExtensionInfo` (not a binding requirement).
- [x] `Mathematics` (was `Mathmatics` typo); `Write-Warning` when a wanted extension isn't found.
- [x] `New-MarkdigPipeline`: `[TextWriter]`/`[File]` + `using namespace System.IO` (module-level); `-DebugParser -LogPath`
      no longer throws; **`$context.Properties.Keys.Count` in a `Write-Debug` still references an undefined `$context`**
      (prints empty; see [still-open](#still-open)).
- [x] `PSMarkdig.psm1` loader: suffix dot-sourced once; `$prefixFile`; `OnRemove` `$name`; accelerator-exists check;
      `$private:__save_pref` saved first + restored. (No `prefix.ps1` shipped; `Test-Path`-guarded.)
- [x] `Import-Markdown -Content @(...)` uses `$collect.AddRange(@($Content))`.
- [x] **P1-2 `Encoding`.** `$result.Encoding` = `Get-FileEncoding`; `Get-FileEncoding` **never `$null`**
      (UTF-8-no-BOM/ASCII/BOM detection); `Export-Markdown` writes original `Encoding`. **Reading uses
      `[File]::ReadAllText($File, $encoding)`**; **`$encoding` reset `$null` per file**; **`UTF8` fallback** if
      `$null`. `Import-Markdown` `using namespace System.IO`. `AGENTS.md` `[File]::ReadAllText($File,$enc)` matches.
      (`ReadAllText(path, enc)` still honors BOM; `Get-FileEncoding` detects BOM. UTF-16 **no-BOM** is heuristic.)
      See [correction](#correction-p1-2-encoding-now-applied).
- [x] `ConvertFrom-MarkdownYamlFrontMatterBlock -Ordered`: `ConvertFrom-Yaml` has no `-Ordered`, returns `[ordered]`.
      `-Ordered` returns `[ordered]` vs `[PSCustomObject]`; `-Options['Ordered']` filtered (no-op); `-AsHashtable`.
      `PSTypeName='PSMarkdig.YamlFrontMatter'`.
- [x] `Update-MarkdownYamlFrontMatterBlock` line ending uses `Get-MarkdownLineEnding`, not hard-coded LF (CRLF preserved).
- [x] `Write-MarkdownElement -AsVT100Encoded` removed. The real **VT100 extension** remains open (below).

### VT100 / terminal output (extension)

- [ ] **Markdig `IMarkdownExtension` + renderer for VT100 / styled/ANSI output.** Removed broken
      `Write-MarkdownElement -AsVT100Encoded` (PowerShell `Microsoft.PowerShell.MarkdownRender.VT100Renderer` is
      `Markdig.Signed`-based; `ObjectRenderers` element mismatch with unsigned Markdig 1.6.0). Keep `Write-MarkdownElement`
      round-trip-only; PowerShell `Show-Markdown` for console. See [ADR-0009](adr/0009-remove-vt100-plan-extension.md).
  - **Candidate reference (saved 2026-12-06; not scheduled; not implemented):**
    <https://github.com/PowerShell/MarkdownRender>. Source repo for PowerShell's `Microsoft.PowerShell.MarkdownRender`.
    **Confirmed `IsPackable`; repo README names NuGet package `Microsoft.PowerShell.MarkdownRender`.** **MIT.**
    Source includes **`VT100Renderer`, `VT100ObjectRenderer`, `VT100EscapeSequences`.** 
    `.csproj`: `netstandard2.0`; **`Markdig.Signed` `0.31.0`, `PrivateAssets=All`.** Renderer `TextRendererBase<VT100Renderer>`;
    registers Header/Paragraph/Leaf/LineBreak/CodeInline/FencedCodeBlock/Emphasis/Link/List/ListItem/Quote; 
    ctor `(TextWriter, PSMarkdownOptionInfo)`. 
  - **Caveat:** package/source targets **`Markdig.Signed`, not unsigned `Markdig` 1.6.0**; `netstandard2.0`; 
    **Markdig version + type conflicts + `PSMarkdownOptionInfo` + TFM + NuGet availability need verification.** 
  - **Possible later paths:** (a) add **`Microsoft.PowerShell.MarkdownRender`** NuGet + use `VT100Renderer` *if* it can
    run against our Markdig assemblies (or bring `Markdig.Signed`, keeping a separate render pass); or (b) **adapt source**
    (`VT100Renderer`, `VT100ObjectRenderer`, `VT100EscapeSequences`, renderers) against **`Markdig 1.6.0`**. Use
    [`assembly-inclusion`](../../.opencode/skills/assembly-inclusion/SKILL.md). 

### Write-back

**`Export-Markdown` is implemented** (PR #28; `public/Output/Export-Markdown.ps1`; `Export-*`, not `Write-Markdown`).

- [x] `Export-Markdown` writes `[MarkdigDocument]` to `-Path` or `$Document.Path`; original `Encoding` (incl. BOM) or
      `-Encoding`; **line endings via Markdig `NewLine`/trivia + `Get-MarkdownLineEnding`** (no re-normalization);
      `-RenderLinkReferences`; `SupportsShouldProcess` `-WhatIf`/`-Confirm`; `-PassThru`; creates output dir.
- [x] End-to-end round trip tests `Import → Export → Import`, CRLF, YAML front matter, encoding, `-WhatIf`, `-PassThru`.
- [ ] `ConvertTo-Markdown*` converters for elements (not just front matter). 
- [ ] **`Export-Markdown` write-back relies on read fidelity; full "modify → compare" round trip** (see above P1-2 note).
- [x] **Corrected:** roadmap said original `LineEnding`; **`LineEnding` no longer exists.** 

### Manifest and dependencies

- [x] `PowerShellVersion='7.6'`; `CompatiblePSEditions=@('Core')`. 
- [x] `RequiredModules`: `Configuration 1.6.0`, `Metadata 1.5.7`, `Yayaml 0.8.0`. 
- [x] Load Markdig once: `RequiredAssemblies=@('bin/Markdig.dll')`; no `Import-DependentLibrary` call. 
      (Private `Import-DependentLibrary.ps1` + tests remain, unused; remove or keep undecided.) 
- [x] `ModuleVersion='0.1.0'` placeholder; build-time version from git tag; `Prerelease`; Conventional Commits → SemVer. 
- [x] `CopyPaths=@('bin')` + `bin/Markdig.dll` + `Directory.build.props` + `net10.0`. 
- [x] `build.psd1` (ModuleBuilder) + `.build.ps1` `Package`/`generateBuildConfig`; explicit public-only exports in built output. 
      **Caveat:** on-disk `stage/`/`out/` artifact may be stale; rebuild. 
- [ ] **Evaluate lower Markdig target framework** for earlier PowerShell 7.x (currently `net10.0` + 7.6). 
- [ ] Remove or keep unused private `Import-DependentLibrary`. 
- [ ] **Rebuild built artifact** so explicit `FunctionsToExport` includes `Export-Markdown`. 

### Design and refactoring — still open

- [ ] **(P1-4) `Set-MarkdownHeading`:** `-Document` currently **mandatory but unused**; comment says "mark dirty" though
      `Modified`/`MarkModified` removed; **Setext→ATX not implemented** for level ≥3 (`IsSetext`, `HeaderChar`,
      `HeaderCharCount`); README example omits `-Document`. 
- [ ] **(P1-4) Make `-Document` optional** on node-level functions; `$ast.SetData('PSMarkdig.Document',$this)` +
      `GetData`, walk `Parent`; inlines via `ContainerInline.ParentBlock`. 
- [ ] Replace duplicated `[MarkdigDocument]`/`[MarkdownDocument]` unwrap+validate with `ArgumentTransformationAttribute`. 
- [ ] Private `New-PSMarkdigErrorRecord`. 
- [ ] Consolidate begin/end `Write-Debug` banners. 
- [ ] Cache `Get-MarkdigType` reflection scan; short-name collisions. (`Get-MarkdigType` now private.) 
- [ ] `New-MarkdigPipeline`: **`$context` undefined** (`$context.Properties.Keys.Count`); `using namespace System.IO`. 
- [ ] `Write-MarkdownElement` link-reference-definition default (currently dropped unless `-RenderLinkReferences`). 
- [ ] Shared selection helper `-First/-Last/-Skip/-SkipLast/-Index/-SkipIndex` (only `Select-FencedCodeBlock` today). 
- [ ] `Set-MarkdownHeading` vs `Update-MarkdownHeading` naming vs verb table. 

### Consistency and docs

**Canonical naming (implemented in `AGENTS.md`):** approved verbs; `<Verb>-Markdown<MarkdigObjectName>`; one fn/file;
shortening aliases; no `*-Markdig*` in `public/`; Markdig plumbing private; explicit `FunctionsToExport`. See
[ADR-0007](adr/0007-verb-and-naming-conventions.md).

- [x] `*-Markdig*` plumbing moved to `private/`; built explicit public-only exports. 
- [x] Front matter canonical `<Verb>-MarkdownYamlFrontMatterBlock`; aliases `Update-MarkdownFrontMatter`, `Update-FrontMatter`. 
- [ ] Rename remaining non-conforming names: `Select-FencedCodeBlock`, `Format-HeadingText`, `Convert-LineEndings`,
      `Get-FileEncoding`, `Test-WindowsLineEnding`. (`Get-MarkdownLineEnding` added; `Convert-LineEndings` etc. are private.) 
- [ ] **README fixes:** `README.md | Import-Markdown` → `Get-Item`/`-Path`; **`Write-Markdown` → `Export-Markdown` /
      `Write-MarkdownElement`**; `Set-MarkdownHeading` add `-Document`; `-Extension` → `-Extensions`. 
- [ ] **`Import-Markdown` help:** `.LINK ConvertTo-MarkdigObject` → public; `.DESCRIPTION` says "line-ending metadata"
      (removed); no `Select-MarkdigYamlFrontMatter` (use `Select-MarkdownYamlFrontMatterBlock`). 
- [x] `build.psd1`. 
- [ ] Generate platyPS help markdown in `docs/`. (`docs/PSMarkdig/` empty.) 
- [ ] Architecture Decision Records — **started** `docs/adr/`. (see below)

### Tests

- [x] `Update-MarkdownYamlFrontMatterBlock` + `Remove-MarkdownYamlFrontMatterBlock` tests. 
- [x] `Get-MarkdownLineEnding` (indirect), `Encoding`/P1-2 (partial), `Export-Markdown`, `Set-MarkdownYamlFrontMatterBlock`. 
- [ ] Tests for `Get-FileEncoding`, `Convert-LineEndings`, `Test-WindowsLineEnding`. 
- [ ] Dedicated `MarkdigDocument` class tests. 
- [ ] Move existing tests to BDD `GIVEN/WHEN/THEN`. 
- [ ] Data-driven element runner `tests/data/<Element>.TestData.psd1`. 
- [ ] End-to-end `Import → modify → Export → re-import → compare`. 

## Still open

- `docs/TURNOVER.md` predates PR #25–#28. 
- `MarkdownExtensionInfo`, `Import-DependentLibrary`, `Convert-LineEndings`, `Get-FileEncoding`, `Test-WindowsLineEnding`
  remain present; see caveats above. 

## Architecture Decision Records

Durable design decisions (done + planned) live in **[docs/adr/](adr/README.md)**. Convention: `NNNN-title.md`,
Michael-Nygard format (`Context` / `Decision` / `Consequences`), `Status: Proposed|Accepted|Deprecated|Superseded`.

## Correction: P1-2 `Encoding` now applied

Earlier narrative (commit `72892da` message + checkpoint + a prior roadmap sync) claimed P1-2 reading was done, then a
review found it **wasn't** (`git show 72892da --stat`: `Import-Markdown.ps1` unmodified; `[File]::ReadAllText($File)`;
no reset; no fallback). **Fixed on `fix/p1-2-encoding-read`.** `Import-Markdown` `AsPath` loop now:

- **`$encoding = $null` reset per file**; 
- detect `$encoding = $File | Get-FileEncoding` (never `$null`); 
- **`if ($null -eq $encoding) { $encoding = [Text.Encoding]::UTF8 }`** fallback; 
- **`Content = [File]::ReadAllText($File, $encoding)`.** 

`$result.Encoding = $encoding`. `AGENTS.md` `[File]::ReadAllText($File,$enc)` matches. 
**.NET `ReadAllText(path, enc)` still detects BOM;** `Get-FileEncoding` independently detects BOM. **`Get-FileEncoding`
`-Path`** (not `-FilePath`, despite `.PARAMETER FilePath`). 
Tests **175/0/1** incl. UTF-16(BOM) + multi-file no-carryover. Stale `Write-Debug "Parsing '$"`. fixed. 
`.DESCRIPTION` "line-ending metadata" removed. **Remaining caveat:** UTF-16 **no-BOM** + non-UTF8 no-BOM rely on
`Get-FileEncoding` heuristics. 

## Markdown Elements

The full list of elements can be found by loading the source module and then running the command
`Get-MarkdigType`. Not every type in the list will need to have functions to manage it (especially the
abstract base classes like `Block`). For each type, the module should supply the standard powershell verbs
of

| Verb        | Functionality                               | Parameters        |
| :---------- | :------------------------------------------ | :---------------- |
| Select      | Locate those elements in a collection       | First, Last, Skip |
| ConvertFrom | Covert the element into a powershell object |                   |
| ConvertTo   | Covert a powershell object into an element  |                   |
| Add         | Insert an element into the AST              |                   |
| Update      | Modify the object in-place                  |                   |
| Remove      | Delete or detatch the element               |                   |

> **Naming note:** canonical `<Verb>-Markdown<MarkdigObjectName>`. `Set-*` **overwrites**; `Update-*` **modifies in
> place**. `Set-MarkdownHeading` currently modifies in place; `Set-MarkdownYamlFrontMatterBlock` overwrites.
> `Set-MarkdownYamlFrontMatterBlock` **requires existing front matter**; no `Add-MarkdownYamlFrontMatterBlock` yet.

The following Elements are scheduled to be added to PSMarkdig

- [ ] MarkdownYamlFrontMatterBlock  *(canonical `MarkdownYamlFrontMatterBlock`)*
  - [x] Select (`Select-MarkdownYamlFrontMatterBlock`)
  - [x] ConvertFrom (`ConvertFrom-MarkdownYamlFrontMatterBlock`)
  - [ ] ConvertTo (`ConvertTo-MarkdownYamlFrontMatterBlock`; `Set-*` is not `ConvertTo-*`)
  - [ ] Add (`Add-MarkdownYamlFrontMatterBlock`; `Set-*` currently requires existing)
  - [x] Update (`Update-MarkdownYamlFrontMatterBlock`; `Set-MarkdownYamlFrontMatterBlock` also exists)
  - [x] Remove (`Remove-MarkdownYamlFrontMatterBlock`, `SupportsShouldProcess`)
- [ ] MarkdownHeadingBlock  *(Markdig type `HeadingBlock`; functions `*-MarkdownHeading`)*
  - [x] Select (`Select-MarkdownHeading`)
  - [ ] ConvertFrom (`Format-HeadingText` covers the text only; not `ConvertFrom-MarkdownHeadingBlock`)
  - [ ] ConvertTo
  - [x] Add (`Add-MarkdownHeading`)
  - [x] Update (`Set-MarkdownHeading`; see P1-4; rename `Update-` vs keep `Set-` undecided)
  - [x] Remove (`Remove-MarkdownHeading`)
- [ ] MarkdownParagraphBlock

The following Elements are in the backlog

- [ ] MarkdownDocument (wrapper exists as `MarkdigDocument`; element-level ops backlog)
- [ ] MarkdownBlankLineBlock
- [ ] MarkdownBlock
- [ ] MarkdownCodeBlock
- [ ] MarkdownFencedCodeBlock
  - [x] Select (`Select-FencedCodeBlock`; naming rename pending)
- [ ] MarkdownHtmlAttributes
- [ ] MarkdownContainerBlock
- [ ] MarkdownHtmlBlock
- [ ] MarkdownLeafBlock
- [ ] MarkdownLinkReferenceDefinition
- [ ] MarkdownLinkReferenceDefinitionGroup
- [ ] MarkdownListBlock
- [ ] MarkdownListItemBlock
  - `Add-MarkdownListItem` named in `AGENTS.md` conventions; not implemented
- [ ] MarkdownEmptyBlock
- [ ] MarkdownQuoteBlock
- [ ] MarkdownAlertBlock
- [ ] MarkdownThematicBreakBlock
  - `Remove-MarkdownThematicBreakBlock` named in `AGENTS.md` conventions; not implemented
- [ ] MarkdownAutolinkInline
- [ ] MarkdownCodeInline
- [ ] MarkdownContainerInline
- [ ] MarkdownDelimiterInline
- [ ] MarkdownEmphasisDelimiterInline
- [ ] MarkdownEmphasisInline
- [ ] MarkdownHtmlEntityInline
- [ ] MarkdownHtmlInline
- [ ] MarkdownInline
- [ ] MarkdownLeafInline
- [ ] MarkdownLineBreakInline
- [ ] MarkdownLinkDelimiterInline
- [ ] MarkdownLinkInline
- [ ] MarkdownLiteralInline
- [ ] MarkdownTaskList
- [ ] MarkdownPipeTableDelimiterInline
- [ ] MarkdownTable
- [ ] MarkdownTableCell
- [ ] MarkdownTableRow
- [ ] MarkdownSmartyPant
- [ ] MarkdownMathBlock
- [ ] MarkdownMathInline
- [ ] MarkdownJiraLink
- [ ] MarkdownFootnote
- [ ] MarkdownFootnoteGroup
- [ ] MarkdownFootnoteLink
- [ ] MarkdownFootnoteLinkReferenceDefinition
- [ ] MarkdownFooterBlock
- [ ] MarkdownFigure
- [ ] MarkdownFigureCaption
- [ ] MarkdownEmojiInline
- [ ] MarkdownDefinitionList
  - [ ] MarkdownDefinitionItem
  - [ ] MarkdownDefinitionTerm
- [ ] MarkdownCustomContainer
- [ ] MarkdownCustomContainerInline
- [ ] MarkdownHeadingLinkReferenceDefinition
- [ ] MarkdownAbbreviation
- [ ] MarkdownAbbreviationInline

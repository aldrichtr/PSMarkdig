---
title: Project Roadmap for PSMarkdig
id: b1cbdd81-4e77-4147-a0d8-334e5530f0e9
---

> **Last reconciled:** 2026-12-10, on `main`, tests **435 passed / 0 failed / 0 skipped** (`runTests.ps1`).
> This roadmap was reconciled against the source tree (not just commit messages).
> **Architecture decisions are recorded as ADRs in [docs/adr/](adr/README.md).**
> **Dated research/correction/handoff notes live in [docs/history/](history/README.md)**, linked from here,
> not pasted inline. Where the original "Review findings (2026-10-07)" said something that is now true, it's
> marked `[x]`; where a stated detail is now wrong, it's corrected.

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
  - `Write-MarkdownElement` renders to a string; `Export-Markdown` writes back to a file (see
    [Write-back](#write-back))

That provides a stable set of functions to be able to create tests with, and prove functionality. Next, Add
functionality for managing each type of markdown element that the markdig library ships with.

> [!Note]- Custom extensions
>
> After the core elements are supported, add custom markdig extensions to support common markdown features
> such as *wikilinks*, *tags*, etc.

## Task vocabulary: Topic vs Group

Every checkbox in this document is either a **Topic** or a **Group**, regardless of indentation depth:

- **Topic** - a leaf checkbox with no child checkboxes under it. This is the atomic, actionable unit of
  work: one branch, one PR, one roadmap tick. Example: `Add (Add-MarkdownYamlFrontMatterBlock)`.
- **Group** - a checkbox (or heading) that has child checkboxes nested under it. Not directly actionable; it
  exists to label a cluster of related Topics and is only `[x]` once every child Topic is `[x]`. Example:
  `MarkdownYamlFrontMatterBlock` (the element line), whose children are the per-verb Topics.

A Topic should name one function, one fix, or one tightly-scoped change - not a bundle of unrelated ones
(e.g. "tests for A, B, and C" should be three sibling Topics under a Group, not one line).

**Order is priority.** Within a section, Topics are worked top-to-bottom; the first unchecked Topic
encountered (depth-first) is "next." Reordering a Topic's position reorders its priority - no separate
backlog/priority field exists.

## Current state (2026-12-10)

- **Module.** PowerShell module `PSMarkdig`, `PowerShellVersion='7.6'`, `CompatiblePSEditions=@('Core')`,
  source layout `source/PSMarkdig`, one function per `.ps1`, `classes/MarkdigDocument.ps1`,
  `prefix`/`suffix`, dev loader `PSMarkdig.psm1`, ModuleBuilder `source/PSMarkdig/build.psd1` +
  `.build.ps1`.
- **Engine.** `[Markdig.Syntax.MarkdownDocument]` + `[Markdig.MarkdownPipeline]` +
  `[Markdig.Parsers.MarkdownParserContext]` wrapped by `MarkdigDocument`. **Single pinned Markdig 1.6.0**
  (unsigned); `net10.0`; loaded once via `RequiredAssemblies=@('bin/Markdig.dll')`. Coexists with
  PowerShell's `Markdig.Signed`. See [ADR-0001](adr/0001-wrap-markdig.md),
  [ADR-0002](adr/0002-pin-single-markdig-load-once.md).
- **`MarkdigDocument`.** Minimal wrapper: `Ast`, `Pipeline`, `Context`, `Path`, `Encoding`. **Removed:**
  `LineEnding`, `Modified`/`MarkModified`, `Extensions`, `ParsedAt`, `Metadata`. Line endings tracked by
  Markdig (`NewLine`/trivia); `Pipeline.Extensions`; `Get-MarkdownLineEnding`. See
  [ADR-0003](adr/0003-minimal-markdigdocument.md), [ADR-0005](adr/0005-line-endings.md).
- **Parsing.** `Import-Markdown` (`-Content`/`-Path`, `[string[]]`, `AddRange`, `-Extensions`,
  `-IgnoreTrivia`, `-DebugParser`/`-LogPath`); private `ConvertTo-MarkdigObject`.
- **Extensions.** `-Extensions` `[string[]]` Markdig **shortcodes**; `+`-joined; `'advanced+yaml'`,
  `'pipetables','yaml'`; opinionated default "all on" list. See
  [ADR-0004](adr/0004-extensions-as-markdig-shortcodes.md).
- **Writing.** `Write-MarkdownElement` (Markdig roundtrip renderer + `YamlFrontMatterRoundtripRenderer` +
  `MarkdigSmartyPantRoundtripRenderer`; `-RenderLinkReferences`; **VT100 removed**) and
  **`Export-Markdown`** write-back. `Export-*`=file, `Write-*`=pipeline. See
  [ADR-0007](adr/0007-verb-and-naming-conventions.md), [ADR-0009](adr/0009-remove-vt100-plan-extension.md).
- **Elements.** `Select-MarkdownHeadingBlock`, `Add-MarkdownHeadingBlock`, `Update-MarkdownHeadingBlock`,
  `Set-MarkdownHeadingBlock`, `Remove-MarkdownHeadingBlock`, `ConvertFrom-MarkdownHeadingBlock`,
  `ConvertTo-MarkdownHeadingBlock`, `Select-MarkdownFencedCodeBlock`, `Add-MarkdownFencedCodeBlock`,
  `Remove-MarkdownFencedCodeBlock`, `Update-MarkdownFencedCodeBlock`, `Set-MarkdownFencedCodeBlock`,
  `ConvertFrom-MarkdownFencedCodeBlock`, `ConvertTo-MarkdownFencedCodeBlock`,
  `Select-MarkdownYamlFrontMatterBlock`, `Add-MarkdownYamlFrontMatterBlock`,
  `ConvertFrom-MarkdownYamlFrontMatterBlock`, `Set-MarkdownYamlFrontMatterBlock`,
  `Update-MarkdownYamlFrontMatterBlock`, `Remove-MarkdownYamlFrontMatterBlock`, `Select-MarkdownListBlock`,
  `Add-MarkdownListBlock`, `Remove-MarkdownListBlock`, `Update-MarkdownListBlock`, `Set-MarkdownListBlock`,
  `ConvertFrom-MarkdownListBlock`, `ConvertTo-MarkdownListBlock`, `Select-MarkdownListItemBlock`,
  `Add-MarkdownListItemBlock`, `Remove-MarkdownListItemBlock`, `Update-MarkdownListItemBlock`,
  `Set-MarkdownListItemBlock`, `ConvertFrom-MarkdownListItemBlock`, `ConvertTo-MarkdownListItemBlock`,
  `Select-MarkdownTableBlock`, `Add-MarkdownTableBlock`, `Remove-MarkdownTableBlock`,
  `Update-MarkdownTableBlock`, `Set-MarkdownTableBlock`, `ConvertFrom-MarkdownTableBlock`,
  `ConvertTo-MarkdownTableBlock`, `Select-MarkdownTableRowBlock`, `Add-MarkdownTableRowBlock`,
  `Remove-MarkdownTableRowBlock`, `Update-MarkdownTableRowBlock`, `Set-MarkdownTableRowBlock`,
  `ConvertFrom-MarkdownTableRowBlock`, `ConvertTo-MarkdownTableRowBlock`, `Select-MarkdownTableCellBlock`,
  `Add-MarkdownTableCellBlock`, `Remove-MarkdownTableCellBlock`, `Update-MarkdownTableCellBlock`,
  `Set-MarkdownTableCellBlock`, `ConvertFrom-MarkdownTableCellBlock`, `ConvertTo-MarkdownTableCellBlock`,
  `Select-MarkdownHtmlAttribute`, `Add-MarkdownHtmlAttribute`, `Remove-MarkdownHtmlAttribute`,
  `Update-MarkdownHtmlAttribute`, `Set-MarkdownHtmlAttribute`, `ConvertFrom-MarkdownHtmlAttribute`,
  `ConvertTo-MarkdownHtmlAttribute`, `Select-MarkdownParagraphBlock`, `Add-MarkdownParagraphBlock`,
  `Remove-MarkdownParagraphBlock`, `Update-MarkdownParagraphBlock`, `Set-MarkdownParagraphBlock`,
  `ConvertFrom-MarkdownParagraphBlock`, `ConvertTo-MarkdownParagraphBlock`, `Select-MarkdownTaskList`,
  `Add-MarkdownTaskList`, `Remove-MarkdownTaskList`, `Update-MarkdownTaskList`, `Set-MarkdownTaskList`,
  `ConvertFrom-MarkdownTaskList`, `ConvertTo-MarkdownTaskList`, `Export-Markdown`, `Write-MarkdownElement`,
  `Import-Markdown`. Every `Select-*` returns a Markdig object wrapped in `[MarkdigElement]` (see
  [ADR-0015](adr/0015-markdigelement-wrapper-for-enumerable-elements.md)), not the raw `[MarkdownObject]` -
  except `MarkdownHtmlAttribute`, whose underlying `Markdig.Renderers.Html.HtmlAttributes` is not itself
  `IEnumerable`, so it is returned/accepted directly. `MarkdownTaskList` is a thin wrapper over
  `MarkdownListItemBlock` - a task-list item is just a `ListItemBlock` with a checkbox inline, not a
  distinct Markdig type (see [ADR-0016](adr/0016-markdowntasklist-thin-wrapper-over-listitemblock.md)). The
  `MarkdownTable`/`MarkdownTableRow`/`MarkdownTableCell` Groups required a custom Roundtrip renderer for GFM
  pipe tables (`MarkdigTableRoundtripRenderer.ps1`) - Markdig ships none - with documented round-trip
  limitations (column width/dash count, intra-table newlines, nested-in-ListItem margin, trailing newline);
  see [ADR-0017](adr/0017-table-family-roundtrip-renderer-and-implementation.md). Markdig also ships no
  Roundtrip renderer for `SmartyPant` (`MarkdigSmartyPantRoundtripRenderer.ps1`) - without it, typographic
  sequences (`--`, `---`, `...`, smart quotes) vanish on round-trip; and the default pipeline disables
  `EmojiAndSmiley`'s ASCII-smiley/arrow substitution (`UseEmojiAndSmiley($false)` in
  `New-MarkdigPipeline.ps1`) so `->`/`:)` aren't rewritten to Unicode glyphs.
- **Conventions.** `AGENTS.md`: approved verbs; `<Verb>-Markdown<MarkdigObjectName>`; one fn/file;
  shortening aliases; **no `*-Markdig*` in `public/`**; plumbing private; explicit public-only exports in
  built module; `Set-*` vs `Update-*`. See [ADR-0007](adr/0007-verb-and-naming-conventions.md).
- **Packaging.** Trunk-based; `feat/`+`fix/<slug>` minimum; PR-only; **merge commit**; Conventional Commits;
  **SemVer from git tag** `vX.Y.Z` (`git describe --tags --match 'v*' --long`; `ModuleVersion` not
  hand-edited); `RequiredModules` pinned (`Configuration 1.6.0`, `Metadata 1.5.7`, `Yayaml 0.8.0`);
  `CopyPaths=@('bin')`; `Directory.build.props`; shipped-DLL fallback; `dotnet` optional locally, required
  in CI/release; `.devcontainer`; `CHANGELOG.md`; `stage/`,`out/`,`obj`,`bin` ignored. See
  [ADR-0010](adr/0010-modulebuilder-packaging-and-versioning.md).
- **`assembly-inclusion`**, **`platyps-docs`**, **`roadmap-topic`**, **`roadmap-add-item`** OpenCode skills
  (generalized, project-agnostic) in `.opencode/skills/`.
- **Git.** `main` at `690ba2e`; PRs through **#48** merged.

## Review findings - reconciled

### Bugs

- [x] `-Extensions` shape agreed. `[string[]]` Markdig shortcodes everywhere; no
      `[PSTypeName('PSMarkdig.MarkdownExtensionInfo')]`; `+`-joined. **Correction:** README uses
      `-Extensions`, not `-Extension`. **Caveat:** private `Get-MarkdigExtension` still *emits*
      `PSMarkdig.MarkdownExtensionInfo` (not a binding requirement).
- [x] `Mathematics` (was `Mathmatics` typo); `Write-Warning` when a wanted extension isn't found.
- [x] `New-MarkdigPipeline`: `[TextWriter]`/`[File]` + `using namespace System.IO` (module-level);
      `-DebugParser -LogPath` no longer throws;
      **`$context.Properties.Keys.Count` in a `Write-Debug` still references an undefined `$context`**
      (prints empty; see [still-open](#still-open)).
- [x] `PSMarkdig.psm1` loader: suffix dot-sourced once; `$prefixFile`; `OnRemove` `$name`;
      accelerator-exists check; `$private:__save_pref` saved first + restored. (No `prefix.ps1` shipped;
      `Test-Path`-guarded.)
- [x] `Import-Markdown -Content @(...)` uses `$collect.AddRange(@($Content))`.
- [x] **P1-2 `Encoding`.** `$result.Encoding` = `Get-FileEncoding`; `Get-FileEncoding` **never `$null`**
      (UTF-8-no-BOM/ASCII/BOM detection); `Export-Markdown` writes original `Encoding`.
      **Reading uses `[File]::ReadAllText($File, $encoding)`**; **`$encoding` reset `$null` per file**;
      **`UTF8` fallback** if `$null`. `Import-Markdown` `using namespace System.IO`. `AGENTS.md`
      `[File]::ReadAllText($File,$enc)` matches. (`ReadAllText(path, enc)` still honors BOM;
      `Get-FileEncoding` detects BOM. UTF-16 **no-BOM** is heuristic.) See
      [docs/history/2026-12-06-p1-2-encoding-correction.md](history/2026-12-06-p1-2-encoding-correction.md).
- [x] `ConvertFrom-MarkdownYamlFrontMatterBlock -Ordered`: `ConvertFrom-Yaml` has no `-Ordered`, returns
      `[ordered]`. `-Ordered` returns `[ordered]` vs `[PSCustomObject]`; `-Options['Ordered']` filtered
      (no-op); `-AsHashtable`. `PSTypeName='PSMarkdig.YamlFrontMatter'`.
- [x] `Update-MarkdownYamlFrontMatterBlock` line ending uses `Get-MarkdownLineEnding`, not hard-coded LF
      (CRLF preserved).
- [x] `Write-MarkdownElement -AsVT100Encoded` removed. The real **VT100 extension** remains open (below).
- [x] **`Write-MarkdownElement` dropped SmartyPants typographic sequences on round-trip** (`--`, `---`,
      `...`, smart quotes; also corrupted the GFM pipe-table header separator `| --- | --- |`) - Markdig's
      `RoundtripRenderer` ships no renderer for `SmartyPant`. Fixed with
      `MarkdigSmartyPantRoundtripRenderer`, registered in `Write-MarkdownElement`. The default pipeline's
      opinionated extension list also silently enabled `EmojiAndSmiley`'s ASCII-smiley/arrow substitution
      (rewriting `->`, `:)`, etc. to Unicode glyphs); fixed by building that extension with
      `UseEmojiAndSmiley($false)` instead of its shortcode. See
      [docs/history/2026-12-28-smartypants-roundtrip-and-emoji-smiley-fix.md](history/2026-12-28-smartypants-roundtrip-and-emoji-smiley-fix.md).

### VT100 / terminal output (extension)

- [ ] **Markdig `IMarkdownExtension` + renderer for VT100 / styled/ANSI output.** Removed broken
      `Write-MarkdownElement -AsVT100Encoded` (PowerShell
      `Microsoft.PowerShell.MarkdownRender.VT100Renderer` is `Markdig.Signed`-based; `ObjectRenderers`
      element mismatch with unsigned Markdig 1.6.0). Keep `Write-MarkdownElement` round-trip-only;
      PowerShell `Show-Markdown` for console. See [ADR-0009](adr/0009-remove-vt100-plan-extension.md).

### Write-back

**`Export-Markdown` is implemented** (PR #28; `public/Output/Export-Markdown.ps1`; `Export-*`, not
`Write-Markdown`).

- [x] `Export-Markdown` writes `[MarkdigDocument]` to `-Path` or `$Document.Path`; original `Encoding`
      (incl. BOM) or `-Encoding`; **line endings via Markdig `NewLine`/trivia + `Get-MarkdownLineEnding`**
      (no re-normalization); `-RenderLinkReferences`; `SupportsShouldProcess` `-WhatIf`/`-Confirm`;
      `-PassThru`; creates output dir.
- [x] End-to-end round trip tests `Import → Export → Import`, CRLF, YAML front matter, encoding, `-WhatIf`,
      `-PassThru`.
- [ ] `ConvertTo-Markdown*` converters for elements (not just front matter).
- [ ] **`Export-Markdown` write-back relies on read fidelity; full "modify → compare" round trip** (see
      [docs/history/2026-12-06-p1-2-encoding-correction.md](history/2026-12-06-p1-2-encoding-correction.md)).
- [x] **Corrected:** roadmap said original `LineEnding`; **`LineEnding` no longer exists.**

### Manifest and dependencies

- [x] `PowerShellVersion='7.6'`; `CompatiblePSEditions=@('Core')`.
- [x] `RequiredModules`: `Configuration 1.6.0`, `Metadata 1.5.7`, `Yayaml 0.8.0`.
- [x] Load Markdig once: `RequiredAssemblies=@('bin/Markdig.dll')`; no `Import-DependentLibrary` call.
      (Private `Import-DependentLibrary.ps1` + tests remain, unused; remove or keep undecided.)
- [x] `ModuleVersion='0.1.0'` placeholder; build-time version from git tag; `Prerelease`; Conventional
      Commits → SemVer.
- [x] `CopyPaths=@('bin')` + `bin/Markdig.dll` + `Directory.build.props` + `net10.0`.
- [x] `build.psd1` (ModuleBuilder) + `.build.ps1` `Package`/`generateBuildConfig`; explicit public-only
      exports in built output. **Caveat:** on-disk `stage/`/`out/` artifact may be stale; rebuild.
- [ ] **Evaluate lower Markdig target framework** for earlier PowerShell 7.x (currently `net10.0` + 7.6).
- [ ] Remove or keep unused private `Import-DependentLibrary`.
- [ ] **Rebuild built artifact** so explicit `FunctionsToExport` includes `Export-Markdown`.

### Design and refactoring - still open

- [ ] **(P1-4) `Update-MarkdownHeadingBlock`:** `-Document` currently **mandatory but unused** in the
      function body (kept for API symmetry with other Heading functions); **Setext→ATX not implemented** for
      level ≥3 (`IsSetext`, `HeaderChar`, `HeaderCharCount`); README example omits `-Document`.
- [ ] **(P1-4) Make `-Document` optional** on node-level functions;
      `$ast.SetData('PSMarkdig.Document',$this)` + `GetData`, walk `Parent`; inlines via
      `ContainerInline.ParentBlock`.
- [ ] Replace duplicated `[MarkdigDocument]`/`[MarkdownDocument]` unwrap+validate with
      `ArgumentTransformationAttribute`.
- [ ] Private `New-PSMarkdigErrorRecord`.
- [ ] Consolidate begin/end `Write-Debug` banners.
- [ ] Cache `Get-MarkdigType` reflection scan; short-name collisions. (`Get-MarkdigType` now private.)
- [ ] `New-MarkdigPipeline`: **`$context` undefined** (`$context.Properties.Keys.Count`);
      `using namespace System.IO`.
- [ ] `Write-MarkdownElement` link-reference-definition default (currently dropped unless
      `-RenderLinkReferences`).
- [ ] Shared selection helper `-First/-Last/-Skip/-SkipLast/-Index/-SkipIndex` (only
      `Select-MarkdownFencedCodeBlock` today).
- [x] **`MarkdigElement` wrapper for enumerable Markdig block/inline types**, mirroring `MarkdigDocument`
      (see [ADR-0003](adr/0003-minimal-markdigdocument.md)): `ListBlock`, `ListItemBlock`, and any other
      `ContainerBlock`/`ContainerInline`-derived type are themselves `IEnumerable`, so PowerShell's pipe
      operator always unrolls a scalar instance held in a variable the moment it is piped
      (`$list | Some-Function`) - a caller-side hazard that cannot be fixed inside the receiving function
      (see [ADR-0014](adr/0014-comma-wrap-enumerable-single-matches.md)'s "Consequences" section).
      ADR-0014's comma-wrap (`,$item`) only guards the *emission* side and was hand-duplicated across files
      in the `MarkdownListBlock`/`MarkdownListItemBlock` Groups; it does not protect a caller piping a
      captured variable. Introduced one generic non-enumerable wrapper class (not a dedicated class per
      Markdig type) that `Select-*`/`ConvertTo-*` return instead of the raw enumerable block/inline,
      superseding the scattered comma-wrap/foreach-guard idiom for these two Groups and used by every future
      Group whose Markdig type is itself enumerable. See
      [ADR-0015](adr/0015-markdigelement-wrapper-for-enumerable-elements.md) (accepted and implemented).
      Both `MarkdownListBlock` (PR #46) and `MarkdownListItemBlock` (PR #45) retrofitted onto
      `MarkdigElement`.

### Consistency and docs

**Canonical naming (implemented in `AGENTS.md`):** approved verbs; `<Verb>-Markdown<MarkdigObjectName>`; one
fn/file; shortening aliases; no `*-Markdig*` in `public/`; Markdig plumbing private; explicit
`FunctionsToExport`. See
[ADR-0007](adr/0007-verb-and-naming-conventions.md).

- [x] `*-Markdig*` plumbing moved to `private/`; built explicit public-only exports.
- [x] Front matter canonical `<Verb>-MarkdownYamlFrontMatterBlock`; aliases `Update-MarkdownFrontMatter`,
      `Update-FrontMatter`.
- [ ] Rename remaining non-conforming names *(Group)*:
  - [x] `Select-FencedCodeBlock` → conforming name (`Select-MarkdownFencedCodeBlock`; alias kept)
  - [x] `Format-HeadingText` → conforming name (`ConvertFrom-MarkdownHeadingBlock`; alias kept)
  - [ ] `Convert-LineEndings` → conforming name (private; `Get-MarkdownLineEnding` added)
  - [ ] `Get-FileEncoding` → conforming name
  - [ ] `Test-WindowsLineEnding` → conforming name
- [x] **README fixes:** `README.md | Import-Markdown` → `Import-Markdown -Path README.md`;
      **`Write-Markdown` → `Export-Markdown` / `Write-MarkdownElement`**; heading example uses
      `Update-MarkdownHeadingBlock -Document`; `-Extension` → `-Extensions`.
- [ ] **`Import-Markdown` help:** `.LINK ConvertTo-MarkdigObject` → public; `.DESCRIPTION` says "line-ending
      metadata" (removed); no `Select-MarkdigYamlFrontMatter` (use `Select-MarkdownYamlFrontMatterBlock`).
- [x] `build.psd1`.
- [x] Generate platyPS help markdown in `docs/`. (`docs/PSMarkdig/*.md`.)
- [ ] Architecture Decision Records - **started** `docs/adr/`. (see below)

### Tests

- [x] `Update-MarkdownYamlFrontMatterBlock` + `Remove-MarkdownYamlFrontMatterBlock` tests.
- [x] `Get-MarkdownLineEnding` (indirect), `Encoding`/P1-2 (partial), `Export-Markdown`,
      `Set-MarkdownYamlFrontMatterBlock`.
- [ ] Tests, per function *(Group)*:
  - [ ] `Get-FileEncoding` tests
  - [ ] `Convert-LineEndings` tests
  - [ ] `Test-WindowsLineEnding` tests
- [ ] Dedicated `MarkdigDocument` class tests.
- [ ] Move existing tests to BDD `GIVEN/WHEN/THEN`.
- [ ] Data-driven element runner `tests/data/<Element>.TestData.psd1`.
- [ ] End-to-end `Import → modify → Export → re-import → compare`.

## Still open

- `MarkdownExtensionInfo`, `Import-DependentLibrary`, `Convert-LineEndings`, `Get-FileEncoding`,
  `Test-WindowsLineEnding` remain present; see caveats above.

## Architecture Decision Records

Durable design decisions (done + planned) live in **[docs/adr/](adr/README.md)**.

Convention: `NNNN-title.md`, Michael-Nygard format (`Context` / `Decision` / `Consequences`),
`Status: Proposed|Accepted|Deprecated|Superseded`.

## Markdown Elements

The full list of elements can be found by loading the source module and then running the command
`Get-MarkdigType`. Not every type in the list will need to have functions to manage it (especially the
abstract base classes like `Block`). For each type, the module should supply the standard powershell verbs
of

| Verb        | Functionality                               | Parameters           | ShouldProcess |
| :---------- | :------------------------------------------ | :------------------- | ------------- |
| Select      | Locate those elements in a collection       | First, Last, Skip    |               |
| Add         | Insert an element into the AST              | Index, Before, After | Yes           |
| Remove      | Delete or detach the element                |                      | Yes           |
| Update      | Modify the object in-place                  |                      | Yes           |
| Set         | Overwrite the object in-place               |                      | Yes           |
| ConvertFrom | Covert the element into a powershell object |                      |               |
| ConvertTo   | Covert a powershell object into an element  |                      |               |

> **Naming note:** canonical `<Verb>-Markdown<MarkdigObjectName>`. `Set-*` **overwrites**; `Update-*`
> **modifies in place**. `Set-MarkdownHeadingBlock` and `Set-MarkdownYamlFrontMatterBlock` overwrite;
> `Update-MarkdownHeadingBlock` and `Update-MarkdownYamlFrontMatterBlock` modify in place.
> `Set-MarkdownYamlFrontMatterBlock` and `Update-MarkdownYamlFrontMatterBlock`
> **require existing front matter**; use `Add-MarkdownYamlFrontMatterBlock` when none exists. `Add` mutates
> the AST, so it carries `SupportsShouldProcess` like `Remove`/`Update`/`Set`.

The following Elements are scheduled to be added to PSMarkdig

- [x] MarkdownYamlFrontMatterBlock
  - [x] Select-MarkdownYamlFrontMatterBlock
  - [x] Add-MarkdownYamlFrontMatterBlock
  - [x] Remove-MarkdownYamlFrontMatterBlock
  - [x] Update-MarkdownYamlFrontMatterBlock
  - [x] Set-MarkdownYamlFrontMatterBlock
  - [x] ConvertFrom-MarkdownYamlFrontMatterBlock
  - [x] ConvertTo-MarkdownYamlFrontMatterBlock
- [x] MarkdownHeadingBlock *(Markdig type `HeadingBlock`; functions `*-MarkdownHeadingBlock`)*
  - [x] Select (`Select-MarkdownHeadingBlock`; alias `Select-MarkdownHeading`)
  - [x] ConvertFrom (`ConvertFrom-MarkdownHeadingBlock`; alias `Format-HeadingText`)
  - [x] ConvertTo (`ConvertTo-MarkdownHeadingBlock`)
  - [x] Add (`Add-MarkdownHeadingBlock`; alias `Add-MarkdownHeading`)
  - [x] Update (`Update-MarkdownHeadingBlock`; renamed from `Set-MarkdownHeading`, no alias - verb semantics
        changed, see [ADR-0011](adr/0011-setmarkdownheading-setext-and-document.md))
  - [x] Set (`Set-MarkdownHeadingBlock`; new, true overwrite semantics - mandatory `-Level`/`-Text`)
  - [x] Remove (`Remove-MarkdownHeadingBlock`; alias `Remove-MarkdownHeading`)
- [x] Enable module documentation workflow with `Microsoft.PowerShell.platyPS`
  - [x] Export existing comment-based help to markdown files in `docs/PSMarkdig`
  - [x] Generate a MarkdownModule File
  - [x] Add a `buildPlatyPSDocs` Invoke-Build task to the project that compiles existing markdown
        documentation files into MAML updateable help
  - [x] Configure the `buildPlatyPSDocs` to run during the Build phase
  - [x] Add a test using `PlatyPS\Test-MarkdownCommandHelp`
- [x] MarkdownFencedCodeBlock
  - [x] Select-MarkdownFencedCodeBlock (Rename `Select-FencedCodeBlock` and validate functionality)
  - [x] Add-MarkdownFencedCodeBlock
  - [x] Remove-MarkdownFencedCodeBlock
  - [x] Update-MarkdownFencedCodeBlock
  - [x] Set-MarkdownFencedCodeBlock
  - [x] ConvertFrom-MarkdownFencedCodeBlock
  - [x] ConvertTo-MarkdownFencedCodeBlock
- [x] MarkdownListBlock
  - [x] Select-MarkdownListBlock
  - [x] Add-MarkdownListBlock
  - [x] Remove-MarkdownListBlock
  - [x] Update-MarkdownListBlock
  - [x] Set-MarkdownListBlock
  - [x] ConvertFrom-MarkdownListBlock
  - [x] ConvertTo-MarkdownListBlock
- [x] MarkdownListItemBlock
  - `Add-MarkdownListItem` named in `AGENTS.md` conventions; implemented as an alias of
    `Add-MarkdownListItemBlock`
  - [x] Select-MarkdownListItemBlock
  - [x] Add-MarkdownListItemBlock
  - [x] Remove-MarkdownListItemBlock
  - [x] Update-MarkdownListItemBlock
  - [x] Set-MarkdownListItemBlock
  - [x] ConvertFrom-MarkdownListItemBlock
  - [x] ConvertTo-MarkdownListItemBlock
- [x] MarkdownParagraphBlock
  - [x] Select-MarkdownParagraphBlock
  - [x] Add-MarkdownParagraphBlock
  - [x] Remove-MarkdownParagraphBlock
  - [x] Update-MarkdownParagraphBlock
  - [x] Set-MarkdownParagraphBlock
  - [x] ConvertFrom-MarkdownParagraphBlock
  - [x] ConvertTo-MarkdownParagraphBlock
- [x] MarkdownTaskList
  - [x] Select-MarkdownTaskList
  - [x] Add-MarkdownTaskList
  - [x] Remove-MarkdownTaskList
  - [x] Update-MarkdownTaskList
  - [x] Set-MarkdownTaskList
  - [x] ConvertFrom-MarkdownTaskList
  - [x] ConvertTo-MarkdownTaskList
- [x] MarkdownHtmlAttribute
  - [x] Select-MarkdownHtmlAttribute
  - [x] Add-MarkdownHtmlAttribute
  - [x] Remove-MarkdownHtmlAttribute
  - [x] Update-MarkdownHtmlAttribute
  - [x] Set-MarkdownHtmlAttribute
  - [x] ConvertFrom-MarkdownHtmlAttribute
  - [x] ConvertTo-MarkdownHtmlAttribute
- [x] MarkdownTable
  - [x] Select-MarkdownTable
  - [x] Add-MarkdownTable
  - [x] Remove-MarkdownTable
  - [x] Update-MarkdownTable
  - [x] Set-MarkdownTable
  - [x] ConvertFrom-MarkdownTable
  - [x] ConvertTo-MarkdownTable
- [x] MarkdownTableRow
  - [x] Select-MarkdownTableRow
  - [x] Add-MarkdownTableRow
  - [x] Remove-MarkdownTableRow
  - [x] Update-MarkdownTableRow
  - [x] Set-MarkdownTableRow
  - [x] ConvertFrom-MarkdownTableRow
  - [x] ConvertTo-MarkdownTableRow
- [x] MarkdownTableCell
  - [x] Select-MarkdownTableCell
  - [x] Add-MarkdownTableCell
  - [x] Remove-MarkdownTableCell
  - [x] Update-MarkdownTableCell
  - [x] Set-MarkdownTableCell
  - [x] ConvertFrom-MarkdownTableCell
  - [x] ConvertTo-MarkdownTableCell

The following Elements are in the backlog

- [ ] MarkdownDocument (wrapper exists as `MarkdigDocument`; element-level ops backlog)
- [ ] MarkdownBlankLineBlock
- [ ] MarkdownBlock
- [ ] MarkdownCodeBlock
- [ ] MarkdownContainerBlock
- [ ] MarkdownHtmlBlock
- [ ] MarkdownLeafBlock
- [ ] MarkdownLinkReferenceDefinition
- [ ] MarkdownLinkReferenceDefinitionGroup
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
- [ ] MarkdownPipeTableDelimiterInline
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

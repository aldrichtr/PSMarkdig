---
title: Project Roadmap for PSMarkdig
id: b1cbdd81-4e77-4147-a0d8-334e5530f0e9
---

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
  - `Write-MarkdownElement` renders to a string; writing back to a file is tracked under
    [Write-back](#write-back-next-milestone)

That provides a stable set of functions to be able to create tests with, and prove functionality. Next,
Add functionality for managing each type of markdown element that the markdig library ships with.

> [!Note]- Custom extensions
>
> After the core elements are supported, add custom markdig extensions to support common markdown features
> such as *wikilinks*, *tags*, etc.

## Review findings (2026-10-07)

Items from a review of the core functionality. These should be addressed before adding support for more
element types.

### Bugs

- [ ] `Import-Markdown -Extensions` is typed `[string[]]`, but `ConvertTo-MarkdigObject` and
      `New-MarkdigPipeline` require `[PSTypeName('PSMarkdig.MarkdownExtensionInfo')]` objects, so the
      documented `-Extensions 'pipetables','yaml'` fails at parameter binding. The README uses a third form
      (`-Extension 'advanced+yaml'`). Pick one shape and make all three agree.
- [ ] `New-MarkdigPipeline` default extension list has `'Mathmatics'` (typo). The `Where-Object -Like` lookup
      returns nothing and the null guard skips it silently, so math is never enabled. `Configuration.psd1`
      spells it `Mathematics`. Consider a `Write-Warning` when a wanted extension is not found.
- [ ] `New-MarkdigPipeline` uses `[TextWriter]` and `[File]` without `using namespace System.IO`, so
      `-DebugParser -LogPath` throws. It also references `$context.Properties`, but `$context` is never
      defined in that function.
- [ ] `PSMarkdig.psm1` loader issues:
  - [ ] Suffix section dot-sources `suffix.ps1` twice (copy of the prefix block, including the "Loading
        prefix" debug message), so `Import-DependentLibrary` runs twice
  - [ ] Prefix section calls `$sourceFiles.Remove(...$_)` with no `$_` in scope; should use `$prefixFile`
  - [ ] `OnRemove` loops over `$typeName` but removes `$typeToExport`, so only the last type accelerator is
        removed
  - [ ] `$fullTypeToExport` is never assigned, so the "accelerator already exists" warning never fires
  - [ ] `$__save_pref` is captured after `$DebugPreference` is changed, and only when debug is on; in the
        normal case the `finally` block sets all three preferences to `$null`
- [ ] `Import-Markdown -Content @(...)` uses `$collect.Add($Content)`, which adds the whole array as one
      element. Binding that to `[string[]]` downstream likely joins it with `$OFS` (spaces) and flattens the
      lines. Use `$collect.AddRange($Content)`. Piped input is not affected.
- [ ] `Import-Markdown` detects the file encoding but never uses it. Use
      `[File]::ReadAllText($File, $encoding)`, and reset `$encoding` per file so a failed detection does not
      reuse the previous file's value.
- [ ] YAML front matter:
  - [ ] `ConvertFrom-MarkdownYamlFrontMatterBlock -Ordered` does not pass `-Ordered` to `ConvertFrom-Yaml`
        (verify the default return type; the comment says it is ordered by default)
  - [ ] `Update-MarkdownYamlFrontMatterBlock` never calls `MarkModified()`
  - [ ] `Update-MarkdownYamlFrontMatterBlock` joins with a hard-coded LF instead of `Get-MarkdownLineEnding`
- [ ] Verify `Write-MarkdownElement -AsVT100Encoded`. `VT100Renderer` is compiled against the Markdig that
      ships with PowerShell, not the 1.1.2 assembly this module loads, so `Write()` will likely fail on a type
      mismatch. Also check for ambiguous `Markdig.Syntax.*` type names when both assemblies are loaded (for
      example after running `Show-Markdown`). Add Pester coverage either way.

### VT100 / terminal output (extension)

- [ ] **Add a Markdig extension for VT100 / terminal output.** Currently `Write-MarkdownElement -AsVT100Encoded`
      (broken: PowerShell's `Microsoft.PowerShell.MarkdownRender.VT100Renderer` is `Markdig.Signed`-based and
      can't consume unsigned `Markdig 1.6.0` objects; `ObjectRenderers` element type mismatch) has been
      **removed from `Write-MarkdownElement`.** Plan a proper **Markdig `IMarkdownExtension` + renderer**
      (`VT100Renderer`, styled/ANSI output) OR a `-AsVT100Encoded` built on `Markdig.Signed`, keeping
      `Write-MarkdownElement` round-trip-only. PowerShell `Show-Markdown` remains for console display.
      Relates to custom extensions + write-back.

### Write-back (next milestone)

- [ ] Add `Export-Markdown` (or `Write-Markdown` to match the README) that writes a `[MarkdigDocument]` to
      `$Document.Path` (or `-Path`) using the original `Encoding` and `LineEnding`
- [ ] Add end-to-end round trip tests: import, modify, export, re-import, compare

### Manifest and dependencies

- [ ] Set `PowerShellVersion = '7.6'` and `CompatiblePSEditions = @('Core')`; the `net10.0` Markdig build
      requires the .NET 10 runtime that PowerShell 7.6 is built on
- [ ] Evaluate a lower Markdig target framework to support earlier PowerShell 7.x releases
- [ ] Declare `RequiredModules` for the YAML functions (`ConvertFrom-Yaml`, `ConvertTo-Yaml`,
      `Update-Object`, `Add-YamlFormat`)
- [ ] Load Markdig once: either `RequiredAssemblies` in the manifest or `Import-DependentLibrary` in
      `suffix.ps1`, not both

### Design and refactoring

- [ ] Make `-Document` optional on node-level functions (`Set-MarkdownHeading`, `Remove-MarkdownHeading`,
      etc.). Register the wrapper on the AST root with `$ast.SetData('PSMarkdig.Document', $this)` in the
      `MarkdigDocument` constructors, then resolve it by walking `Parent` to the root and calling
      `GetData('PSMarkdig.Document')`. Inlines reach their block via `ContainerInline.ParentBlock`.
- [ ] Replace the duplicated "unwrap `[MarkdigDocument]` / validate `[MarkdownDocument]`" block in each
      `Select-*` function with an `ArgumentTransformationAttribute` class
- [ ] Add a private `New-PSMarkdigErrorRecord` helper for the repeated error-record wrapping
- [ ] Consolidate the begin/end `Write-Debug` banners into a helper
- [ ] Cache the `Get-MarkdigType` reflection scan. `Select-MarkdigDescendant` re-scans the assembly on every
      short-name lookup, and a short name that matches more than one type breaks the `-as [Type]` cast.
- [ ] `Set-MarkdownHeading`: when setting level 3 or higher on a Setext heading, convert it to ATX
      (`IsSetext = $false`, set `HeaderChar` and `HeaderCharCount`)
- [ ] Decide whether `Write-MarkdownElement` should drop link reference definitions by default (it does unless
      `-RenderLinkReferences` is given); a plain round trip may lose `[ref]: url` lines
- [ ] Add a shared selection helper so every `Select-*` function supports `-First`, `-Last`, `-Skip`,
      `-SkipLast`, `-Index`, and `-SkipIndex` (currently only `Select-FencedCodeBlock` does)

### Consistency and docs

Canonical naming convention: **approved verbs; `<Verb>-Markdown<MarkdigObjectName>`; one function per
`.ps1`, file name = function name; shortening aliases allowed; no `*-Markdig*` in `public/`; keep Markdig
plumbing private + explicit `FunctionsToExport`.** See `AGENTS.md` → Conventions.

- [ ] Rename functions that do not follow `<Verb>-Markdown<MarkdigObjectName>`: `Select-FencedCodeBlock`,
      `Format-HeadingText`, `Convert-LineEndings`, `Get-FileEncoding`, `Test-WindowsLineEnding`, …
- [ ] Pick one name for the front matter functions (`...YamlFrontMatterBlock` vs `...YamlFrontMatter`;
      canonical `<Verb>-MarkdownYamlFrontMatterBlock`)
- [ ] Move `*-Markdig*` plumbing out of `public/` (`Select-MarkdigDescendant`, `Get-MarkdigType`,
      `Get-MarkdigExtension`, `Get-MarkdigAttribute`) to `private/`, or rename `<Verb>-Markdown*`; export
      an explicit list, not `'*'`
- [ ] Fix the README examples:
  - [ ] `README.md | Import-Markdown` runs `README.md` as a command; use `Get-Item` or `-Path`
  - [ ] `Write-Markdown` does not exist yet (see [Write-back](#write-back-next-milestone))
  - [ ] `Set-MarkdownHeading` requires `-Document` (until it is made optional, above)
  - [ ] `-Extension` parameter name does not match `-Extensions`
- [ ] Fix the `Import-Markdown` help example: `Select-MarkdigYamlFrontMatter` does not exist
- [x] Add the `build.psd1` (ModuleBuilder) file (`source/PSMarkdig/build.psd1`) + `.build.ps1` `Package`/`generateBuildConfig`; built module has explicit public-only exports
- [ ] Generate platyPS help markdown in `docs/`

### Tests

- [ ] Add tests for `Update-MarkdownYamlFrontMatterBlock` and `Remove-MarkdownYamlFrontMatterBlock`
- [ ] Add tests for `Get-FileEncoding`, `Convert-LineEndings`, and `Test-WindowsLineEnding`
- [ ] Add tests for the `MarkdigDocument` class
- [ ] Move existing tests to the BDD structure
      (`Context 'GIVEN ...'` > `Context 'WHEN ...'` > `It 'THEN ...'`)
- [ ] Build a data-driven element runner with one `tests/data/<Element>.TestData.psd1` per element type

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

The following Elements are scheduled to be added to PSMarkdig

- [ ] MarkdownYamlFrontMatterBlock
  - [x] Select (`Select-MarkdownYamlFrontMatterBlock`)
  - [x] ConvertFrom (`ConvertFrom-MarkdownYamlFrontMatterBlock`)
  - [ ] ConvertTo
  - [ ] Add
  - [x] Update (`Update-MarkdownYamlFrontMatterBlock`)
  - [x] Remove (`Remove-MarkdownYamlFrontMatterBlock`)
- [ ] MarkdownHeadingBlock
  - [x] Select (`Select-MarkdownHeading`)
  - [ ] ConvertFrom (`Format-HeadingText` covers the text only)
  - [ ] ConvertTo
  - [x] Add (`Add-MarkdownHeading`)
  - [x] Update (`Set-MarkdownHeading`; rename to `Update-` per the verb table, or keep `Set-` and update the
        table)
  - [x] Remove (`Remove-MarkdownHeading`)
- [ ] MarkdownParagraphBlock

The following Elements are in the backlog

- [ ] MarkdownDocument
- [ ] MarkdownBlankLineBlock
- [ ] MarkdownBlock
- [ ] MarkdownCodeBlock
- [ ] MarkdownFencedCodeBlock
  - [x] Select (`Select-FencedCodeBlock`)
- [ ] MarkdownHtmlAttributes
- [ ] MarkdownContainerBlock
- [ ] MarkdownHtmlBlock
- [ ] MarkdownLeafBlock
- [ ] MarkdownLinkReferenceDefinition
- [ ] MarkdownLinkReferenceDefinitionGroup
- [ ] MarkdownListBlock
- [ ] MarkdownListItemBlock
- [ ] MarkdownEmptyBlock
- [ ] MarkdownQuoteBlock
- [ ] MarkdownAlertBlock
- [ ] MarkdownThematicBreakBlock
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

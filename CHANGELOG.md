# Changelog

All notable changes to this project are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html). Versions are computed at build time from git
tag + commits-since + short SHA (see `AGENTS.md`).

## [Unreleased]

### Added

- Full `MarkdownHeadingBlock` element support: `Select-MarkdownHeadingBlock`, `Add-MarkdownHeadingBlock`,
  `Update-MarkdownHeadingBlock`, `Set-MarkdownHeadingBlock`, `Remove-MarkdownHeadingBlock`,
  `ConvertFrom-MarkdownHeadingBlock`, `ConvertTo-MarkdownHeadingBlock`. Renamed from the old
  `*-MarkdownHeading`/`Format-HeadingText` names to the canonical `HeadingBlock` suffix (aliases kept for
  pure renames); `Set-MarkdownHeading`'s in-place behavior became `Update-MarkdownHeadingBlock`, and a new
  `Set-MarkdownHeadingBlock` adds true overwrite semantics. See
  [ADR-0013](docs/adr/0013-headingblock-naming-and-set-update-split.md).
- `Add-MarkdownYamlFrontMatterBlock` and `ConvertTo-MarkdownYamlFrontMatterBlock`, completing the
  `MarkdownYamlFrontMatterBlock` element (Select/Add/Remove/Update/Set/ConvertFrom/ConvertTo).
- `SupportsShouldProcess` on `Add-MarkdownHeading` and `Add-MarkdownYamlFrontMatterBlock`, matching
  `Remove`/`Update`/`Set`; `Add` is now documented as `ShouldProcess = Yes` in the Markdown Elements verb
  table.
- Module documentation workflow with `Microsoft.PowerShell.PlatyPS`: comment-based help exported to
  `docs/PSMarkdig/*.md` plus a `PSMarkdig.md` module page, a `buildPlatyPSDocs` Invoke-Build task that
  compiles that markdown into MAML updatable help and installs it into the staged module's `en-US` folder
  (wired into the default build chain), and a Pester test validating the generated markdown with
  `Test-MarkdownCommandHelp`.
- Project conventions in `AGENTS.md` (naming, verb semantics, branching, versioning).
- ModuleBuilder packaging: `source/PSMarkdig/build.psd1`, `.build.ps1` (`Package`, `generateBuildConfig`,
  `Validate`, `Compile`, `Test`, `Clean`, `add_markdig_lib`), `requirements.psd1`, `CHANGELOG.md`.
- Single **Markdig 1.6.0** load; `RequiredAssemblies`; `PowerShellVersion 7.6`; `CompatiblePSEditions Core`;
  `RequiredModules` (`Configuration`, `Metadata`, `Yayaml`, pinned).
- Full `MarkdownFencedCodeBlock` element support: `Select-MarkdownFencedCodeBlock` (renamed from
  `Select-FencedCodeBlock`, alias kept, with a new `-Language` filter), `Add-MarkdownFencedCodeBlock`,
  `Remove-MarkdownFencedCodeBlock`, `Update-MarkdownFencedCodeBlock`, `Set-MarkdownFencedCodeBlock`,
  `ConvertFrom-MarkdownFencedCodeBlock`, `ConvertTo-MarkdownFencedCodeBlock`.
- Full `MarkdownListBlock` element support: `Select-MarkdownListBlock`, `Add-MarkdownListBlock`,
  `Remove-MarkdownListBlock`, `Update-MarkdownListBlock`, `Set-MarkdownListBlock`,
  `ConvertFrom-MarkdownListBlock`, `ConvertTo-MarkdownListBlock`. Covers the list container itself
  (`IsOrdered`, `BulletType`, `OrderedStart`/`OrderedDelimiter`, `IsLoose`) rather than individual list
  items (see `MarkdownListItemBlock`), using a reparse-and-splice construction for `Add`/`Set`/`ConvertTo`
  and in-place mutation for `Update` so ordered-list numbering round-trips correctly through Markdig's
  `Roundtrip.ListRenderer`.
- Full `MarkdownListItemBlock` element support: `Select-MarkdownListItemBlock`, `Add-MarkdownListItemBlock`
  (alias `Add-MarkdownListItem`), `Remove-MarkdownListItemBlock`, `Update-MarkdownListItemBlock`,
  `Set-MarkdownListItemBlock`, `ConvertFrom-MarkdownListItemBlock`, `ConvertTo-MarkdownListItemBlock`.
  Covers individual list-item content and task-list `-Checked`/`-Unchecked` state, including ordered and
  unordered items and the trailing `LineBreakInline` bookkeeping needed for correct roundtrip rendering when
  items are added, removed, or edited within a list.
- Full `MarkdownTaskList` element support (`Select-MarkdownTaskList`, `Add-MarkdownTaskList`,
  `Remove-MarkdownTaskList`, `Update-MarkdownTaskList`, `Set-MarkdownTaskList`,
  `ConvertFrom-MarkdownTaskList`, `ConvertTo-MarkdownTaskList`), implemented as a thin wrapper over
  `MarkdownListItemBlock`'s task-item handling - a markdown task-list item is just a `ListItemBlock` with a
  checkbox inline, not a distinct Markdig type, so callers never need to pass `-TaskList` themselves.
  `ConvertFrom-MarkdownTaskList` returns a structured `[PSCustomObject]` (`Text`/`Checked`) instead of a
  flat string. See [ADR-0016](docs/adr/0016-markdowntasklist-thin-wrapper-over-listitemblock.md).
- `MarkdigElement` wrapper class (`source/PSMarkdig/classes/MarkdigElement.ps1`), mirroring
  `MarkdigDocument`'s existing non-enumerable-wrapper pattern: a single generic, reusable wrapper for any
  Markdig block/inline type that is itself `IEnumerable` (`ContainerBlock`, `ContainerInline`), closing the
  pipeline-unroll hazard by construction, including the pipe-a-captured-variable case that ADR-0014's
  comma-wrap pattern could not close. See
  [ADR-0015](docs/adr/0015-markdigelement-wrapper-for-enumerable-elements.md).
- Full `MarkdownTable`, `MarkdownTableRow`, and `MarkdownTableCell` element support (Select/Add/Remove/
  Update/Set/ConvertFrom/ConvertTo for each, 21 functions total), including column alignment (`-Alignment`)
  on the table-level functions and `ColumnSpan`/`RowSpan` on table-cell functions. Required a custom
  Roundtrip renderer for GFM pipe tables (`MarkdigTableRoundtripRenderer.ps1`), since Markdig ships none;
  documented round-trip limitations (column width/dash count, intra-table newlines, margin loss for a table
  nested two-or-more blocks deep in a `ListItemBlock`, trailing newline) are recorded in
  [ADR-0017](docs/adr/0017-table-family-roundtrip-renderer-and-implementation.md).
- Full `MarkdownHtmlAttribute` element support: `Select-MarkdownHtmlAttribute`, `Add-MarkdownHtmlAttribute`,
  `Remove-MarkdownHtmlAttribute`, `Update-MarkdownHtmlAttribute`, `Set-MarkdownHtmlAttribute`,
  `ConvertFrom-MarkdownHtmlAttribute`, `ConvertTo-MarkdownHtmlAttribute`. Covers the
  `Markdig.Renderers.Html.HtmlAttributes` generic-attribute metadata (`{#id .class key=value}`) attached to
  a block/inline via `HtmlAttributesExtensions`, rather than a block/inline itself. `HtmlAttributes` is a
  plain object - not itself `IEnumerable` - so these functions return/accept it directly without the
  `[MarkdigElement]` wrapper (ADR-0015 only applies to enumerable Markdig types). `Add-*` is additive only
  (never overwrites existing id/class/property values), `Update-*` merges in place, and `Set-*` replaces the
  whole `HtmlAttributes` wholesale.
- Full `MarkdownParagraphBlock` element support (Select/Add/Remove/Update/Set/ConvertFrom/ConvertTo).

### Changed

- `<Verb>-Markdown<MarkdigObjectName>` naming; `<Verb>-Markdown<MarkdigObjectName>.ps1` file names;
  shortening aliases; no `*-Markdig*` in `public/`.
- `*-Markdig*` plumbing moved to `private/`; `Select-MarkdigElement` + `ConvertFrom-MarkdigObject` aliases
  removed.
- Built module emits explicit public-only `FunctionsToExport`.
- Markdig loading via `RequiredAssemblies` (no second `Import-DependentLibrary`); dropped Markdig 1.1.2.
- `MarkdownListBlock` and `MarkdownListItemBlock` functions now accept and return `[MarkdigElement]` instead
  of the raw `ListBlock`/`ListItemBlock`, superseding ADR-0014's comma-wrap/foreach-guard pattern for these
  two Groups (see [ADR-0015](docs/adr/0015-markdigelement-wrapper-for-enumerable-elements.md)).

### Fixed

- `[ContainerInline]::AppendChild()`'s return value no longer leaks onto the pipeline from
  `Add-MarkdownHeadingBlock`, `Update-MarkdownHeadingBlock`, and `Set-MarkdownHeadingBlock` when combined
  with `-PassThru`.
- `ConvertFrom-MarkdownHeadingBlock` (formerly `Format-HeadingText`) no longer accumulates text across
  pipeline items, and `-NoLink` now appends instead of overwriting so surrounding text in a mixed heading
  isn't dropped.
- `New-MarkdigPipelineBuilder -TrackTrivia` now calls Markdig's `[MarkdownExtensions]::EnableTrackTrivia()`
  instead of setting `MarkdownPipelineBuilder.TrackTrivia` directly. Setting the property alone left
  `FencedCodeBlockParser.InfoParser` at its default implementation, so fenced code blocks lost their info
  string (language) and the newline after the opening fence whenever a document was rendered through the
  `RoundtripRenderer`.
- `Add-MarkdownHeadingBlock` built its blank-line separator with `[StringSlice]::Empty`, whose `NewLine` is
  `None`, so the inserted heading never actually landed on its own line in roundtrip output. The separator
  now carries a real line ending.
- `ConvertFrom-`, `Remove-`, `Set-`, and `Update-MarkdownListItemBlock` reassigned a local variable whose
  name differed from the `[MarkdigElement]$ListItem` parameter only by case (PowerShell variable names are
  case-insensitive), so assigning the unwrapped raw `ListItemBlock` into it threw a cast exception at
  runtime. Found and fixed while retrofitting these functions for `MarkdigElement`.
- `Write-MarkdownElement` silently dropped every SmartyPants typographic sequence (`--`, `---`, `...`, smart
  quotes, `<<`/`>>`) on round-trip - Markdig's `RoundtripRenderer` registers no renderer for `SmartyPant`,
  so a parsed one fell through to the no-op leaf-inline fallback. Added `MarkdigSmartyPantRoundtripRenderer`
  (`source/PSMarkdig/classes/MarkdigSmartyPantRoundtripRenderer.ps1`), registered ahead of the default
  renderers in `Write-MarkdownElement`, which reconstructs the original text from
  `SmartyPant.Type`/`.OpeningCharacter` losslessly. Also fixes the GFM pipe-table header separator
  (`| --- | --- |`), which parses through the same `SmartyPants` `Dash3` type and was rendering as
  `|  |  |`.
- `New-MarkdigPipeline`'s default/opinionated extension list enabled `EmojiAndSmiley` through its `'emojis'`
  shortcode, which maps to `UseEmojiAndSmiley($true)` - ASCII-smiley/arrow substitution *on* - silently
  rewriting literal sequences like `->`, `=>`, `<=`, `:)` into Unicode glyphs on every parse, a lossy,
  surprising transform for a markdown-*editing* library that also broke round-trip. The default pipeline now
  adds the extension directly via `UseEmojiAndSmiley($false)` (no shortcode exists for the smiley-disabled
  overload) - named emoji shortcodes (`:smile:`) remain enabled; ASCII smileys/arrows do not.

### Breaking

- `Set-MarkdownHeading` is removed (no alias); its in-place behavior moved to `Update-MarkdownHeadingBlock`.
  Use `Set-MarkdownHeadingBlock` for overwrite semantics instead.
- `MarkdownListBlock`/`MarkdownListItemBlock` functions' `-List`/`-ListItem` (and other affected) parameters
  now take `[MarkdigElement]` instead of the raw `Markdig.Syntax.ListBlock`/`ListItemBlock`; see
  [ADR-0015](docs/adr/0015-markdigelement-wrapper-for-enumerable-elements.md).

## [0.1.0] - Unreleased

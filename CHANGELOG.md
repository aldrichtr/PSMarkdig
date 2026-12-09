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

### Changed

- `<Verb>-Markdown<MarkdigObjectName>` naming; `<Verb>-Markdown<MarkdigObjectName>.ps1` file names;
  shortening aliases; no `*-Markdig*` in `public/`.
- `*-Markdig*` plumbing moved to `private/`; `Select-MarkdigElement` + `ConvertFrom-MarkdigObject` aliases
  removed.
- Built module emits explicit public-only `FunctionsToExport`.
- Markdig loading via `RequiredAssemblies` (no second `Import-DependentLibrary`); dropped Markdig 1.1.2.

### Fixed

- `[ContainerInline]::AppendChild()`'s return value no longer leaks onto the pipeline from
  `Add-MarkdownHeadingBlock`, `Update-MarkdownHeadingBlock`, and `Set-MarkdownHeadingBlock` when combined
  with `-PassThru`.
- `ConvertFrom-MarkdownHeadingBlock` (formerly `Format-HeadingText`) no longer accumulates text across
  pipeline items, and `-NoLink` now appends instead of overwriting so surrounding text in a mixed heading
  isn't dropped.

### Breaking

- `Set-MarkdownHeading` is removed (no alias); its in-place behavior moved to `Update-MarkdownHeadingBlock`.
  Use `Set-MarkdownHeadingBlock` for overwrite semantics instead.

## [0.1.0] - Unreleased

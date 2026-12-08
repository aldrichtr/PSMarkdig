# Changelog

All notable changes to this project are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html). Versions are computed at build time from git
tag + commits-since + short SHA (see `AGENTS.md`).

## [Unreleased]

### Added

- `Add-MarkdownYamlFrontMatterBlock` and `ConvertTo-MarkdownYamlFrontMatterBlock`, completing the
  `MarkdownYamlFrontMatterBlock` element (Select/Add/Remove/Update/Set/ConvertFrom/ConvertTo).
- `SupportsShouldProcess` on `Add-MarkdownHeading` and `Add-MarkdownYamlFrontMatterBlock`, matching
  `Remove`/`Update`/`Set`; `Add` is now documented as `ShouldProcess = Yes` in the Markdown Elements verb
  table.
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

## [0.1.0] - Unreleased

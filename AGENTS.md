---
title: Agent instructions
---

## Overview

This is the PSMarkdig project. An open-source PowerShell module project
[hosted on github](https://github.com/aldrichtr/PSMarkdig)
The goal of this project is to build a PowerShell module for working with text in the Markdown format.
Although there are already some native functions and other modules that are intended to work with Markdown,
there are not many (if any) that allow the user to work with the markdown programmatically.

The underlying parsing library is [markdig](https://github.com/xoofx/markdig) which is used to create an
Abstract Syntax Tree (AST) of the given markdown, and there are PowerShell functions for operating on the
AST.

For additional details see the following documents:

- [Project Structure](docs/Agents/project-structure.md) Provides more details on the project's directory
  structure and each directory's purpose
- [Style Guide](docs/Agents/style-guide.md) Catalog of named PowerShell idioms used in this project (code
  shapes, not naming/branching rules - see Conventions below for those)
- [Roadmap](docs/ROADMAP.md) Living task list (`Topic`/`Group` checkboxes); the single source for "what's
  next"
- [Architecture Decision Records](docs/adr/README.md) Durable design decisions
- [History](docs/history/README.md) Dated, append-only research notes, corrections, and session handoffs -
  not edited after the fact

## Branching Strategy

Lightweight **trunk-based** development. (The project previously used GitHub issues; it now uses
**pull requests only**.) `main` is protected trunk; no direct commits; `main` is always green and
releasable.

1. `main` is the default branch; keep it protected (no direct pushes; CI must pass).
2. Branch short-lived off latest `main`: **`feat/<slug>`**, **`fix/<slug>`**, `docs/<slug>`, `chore/<slug>`,
   `refactor/<slug>`, `test/<slug>` (`(fix|feat)/<slug>` minimum). slug = kebab-case; no `wip`. Keep
   branches short; sync `main`; one logical change. **Conventional Commits.**
3. **Pull requests only.** Push the branch, open a PR, CI `Validate -> Test -> Package` green.
   **Merge commit** (not squash/rebase) - version is computed from commits-since-tag. (No need to push
   before opening a PR.)
4. **Release:** tag `vX.Y.Z` on `main`. Optional `release/vX.Y.Z` for stabilization. **Hotfix:**
   `fix/<slug>` off `main`, merge, tag `vX.Y.Z+1`. No parallel release lines pre-1.0.
5. After merge: `git switch main && git pull`.
6. Keep `docs/` changes with code. `CHANGELOG.md` per release.

## Versions

**SemVer 2.0.0** `MAJOR.MINOR.PATCH`. `breaking -> MAJOR`, `feat -> MINOR`, `fix -> PATCH`. Pre-1.0 (project
is `0.x`): breaking changes bump `MINOR`; `1.0.0` when `Import-Markdown` / `Select-*` / `Convert*` /
`Export-Markdown` contracts stabilize.

- **Tag releases `vX.Y.Z`** on `main`; annotated; `v`-prefix. Prerelease `vX.Y.Z-rc.N`/`-beta.N`.
- **Computed at *build time*** (existing): `git describe --tags --match 'v*' --long` ->
  **`vX.Y.Z-<n>-g<shortsha>`**; tag -> `X.Y.Z`; no tag -> `0.1.0-<sha>` (fallback `0.1.0`). `--dirty`
  optional. Passed as `SemVer` to `Build-Module`. `ModuleVersion` not hand-edited in source. Example
  `v0.1.0-3-ae55f82`.
- **PowerShell module:** `ModuleVersion X.Y.Z` + **`Prerelease`** for `X.Y.Z-rc.N`.
  `PowerShellVersion='7.6'`, `CompatiblePSEditions=@('Core')`. (`PSMarkdig.psd1` `ModuleVersion 0.1.0`
  placeholder; built sets it.)
- **Conventional Commits** reinforce SemVer + changelog: `feat`, `fix`, `docs`, `refactor`, `test`, `chore`,
  `build`, `ci`, `perf`; `scope`; `feat!:`/`BREAKING CHANGE:` -> `MAJOR`.
- **Versioning source** = git tag. Simplest no-`dotnet`: current `.build.ps1` `git describe` + `SemVer`.
  Optional richer (matches `../PowerGit`): **GitVersion** (`GitVersion.yml`, `dotnet-gitversion`, `SemVer`;
  needs `dotnet`).
- **PSMarkdig version independent of** **Markdig 1.6.0** pin + `RequiredModules`
  (`Configuration`,`Metadata`, `Yayaml`, pinned) + `RequiredAssemblies`. **`CHANGELOG.md`.**

## Conventions

### Function naming

- Follow PowerShell **verb-noun** with **approved verbs only** (see `Get-Verb`; enforced by the
  PSScriptAnalyzer `PSUseApprovedVerbs` rule). Don't invent verbs; pick the closest approved one.
- Noun pattern: **`<Verb>-Markdown<MarkdigObjectName>`** - the literal `Markdown`, then the Markdig object
  name. The Markdig assembly spells the noun `Markdig...`; this module exposes `Markdown...`. Examples:
  `Select-MarkdownHeadingBlock`, `ConvertFrom-MarkdownYamlFrontMatterBlock`,
  `Update-MarkdownYamlFrontMatterBlock`, `Set-MarkdownYamlFrontMatterBlock`, `Add-MarkdownListItem`,
  `Remove-MarkdownThematicBreakBlock`. (Not `Select-Markdig...`, not `Format-...`, not bare `Convert-...`.)
- **One function per file; the `.ps1` file name matches the function name**
  (`<Verb>-Markdown<MarkdigObjectName>.ps1`).
- **Shortening aliases** are allowed for convenience, but the canonical name stays
  `<Verb>-Markdown<MarkdigObjectName>`. Declare aliases with `[Alias('...')]`. Keep `Set-*` vs `Update-*`
  semantics below; don't alias across verbs with different meaning.
- **No `*-Markdig*` functions in `public/`.** Any `*-Markdig*` function either moves to `private/` or is
  renamed to `<Verb>-Markdown<MarkdigObjectName>`. (`MarkdigDocument`, the class, keeps its name.)
- Keep Markdig **plumbing** (`ConvertTo-MarkdigObject`, `Get-MarkdigType`, `Select-MarkdigDescendant`,
  `Get-MarkdigExtension`, `Get-MarkdigAttribute`, `Get-MarkdigPipeline`, `New-MarkdigPipeline*`,
  `Import-DependentLibrary`, `*Completer`, ...) **private**; place it in `private/`, never `public/`. The
  **built** module (ModuleBuilder) emits an explicit public-only `FunctionsToExport`, `AliasesToExport`,
  `CmdletsToExport=@()`, `VariablesToExport=@()`. (Source/dev `PSMarkdig.psd1` may use `'*'` for testing;
  `FunctionsToExport='*'` is *not* a license to export `*-Markdig*`.) Public = `Import-Markdown`,
  `Select-Markdown*`, `ConvertFrom-Markdown*`, `ConvertTo-Markdown*`, `Add-Markdown*`, `Set-Markdown*`,
  `Update-Markdown*`, `Remove-Markdown*`, `Write-MarkdownElement`, `Export-Markdown`.

### Verb semantics

- **`Set-*` overwrites.** Replace the target (or a named property) wholesale.
- **`Update-*` modifies in place.** Partial merge/apply.
- `Select-*` returns raw Markdig objects; `ConvertFrom-*` / `ConvertTo-*` handle conversion.
- `Add-*` inserts; `Remove-*` deletes; `Export-*` writes to a file (pipeline string output is
  `Write-MarkdownElement`); `Out-*`/`Write-Host` go to the host.

Verify: `Get-Verb | Sort-Object Verb`, and
`Get-Command -Module PSMarkdig | Where-Object Verb -NotIn (Get-Verb).Verb`.

### Code-level idioms

Named, recurring code shapes (string building, output formatting, etc.) are cataloged separately in
[docs/Agents/style-guide.md](docs/Agents/style-guide.md) rather than here - naming/verb-semantics are
contracts callers depend on; idioms are style and can evolve independently.

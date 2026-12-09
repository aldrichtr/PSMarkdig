# 0012. `AGENTS.md` canonical project conventions; recorded as ADRs

- Status: Accepted
- Date: 2026-12-06

## Context

`AGENTS.md` (agent instructions) captures project conventions. Humans + agents need durable rationale. This
ADR records that **`AGENTS.md` is the live authority** and maps its conventions onto ADRs; nothing here
changes it.

## Decision

**`AGENTS.md` remains authoritative** for conventions. These are **Accepted**:

### Branching / process / versioning → [ADR-0010](0010-modulebuilder-packaging-and-versioning.md)

- Lightweight trunk-based. `main` protected, no direct commits, CI `Validate -> Test -> Package`, always
  green.
- `feat/<slug>`,`fix/<slug>` min; `docs/`,`chore/`,`refactor/`,`test/`; kebab; no `wip`; short; sync main;
  one change.
- **PR-only.** Push→PR→CI→**merge commit** (not squash/rebase); version=commits-since-tag;
  `git switch main && git pull`.
- **Conventional Commits.** SemVer 2.0.0; tag `vX.Y.Z`; **build-time version from git tag**
  `vX.Y.Z-<n>-g<sha>`; `SemVer`→`Build-Module`; `ModuleVersion` not hand-edited; `Prerelease`; pre-1.0;
  `1.0.0` at stable contracts.
- `CHANGELOG.md` per release. Keep `docs/` with code.

### Naming / verbs → [ADR-0007](0007-verb-and-naming-conventions.md)

- **Approved verbs only.** **`<Verb>-Markdown<MarkdigObjectName>`.**
  **One function per file; file=function.** **Shortening aliases** `[Alias]`, canonical stays, don't alias
  across verbs. **No `*-Markdig*` in `public/`.** Markdig plumbing **private**. `MarkdigDocument` class
  keeps name.
- **`Set-*` overwrites; `Update-*` modifies in place.** `Select-*` raw; `ConvertFrom-*`/`ConvertTo-*`.
  **`Export-*` file; `Write-MarkdownElement`→pipeline string; `Out-*`/`Write-Host`.**
  `Public=Import-Markdown,Select-Markdown*, ConvertFrom-Markdown*,ConvertTo-Markdown*,Add-Markdown*,Set-Markdown*,Update-Markdown*,Remove-Markdown*,Write-MarkdownElement,Export-Markdown`.
- `classes/*.ps1`.

### Packaging → [ADR-0010](0010-modulebuilder-packaging-and-versioning.md), [ADR-0002](0002-pin-single-markdig-load-once.md)

- **ModuleBuilder.**
  `build.psd1`,`.build.ps1`,`PSMarkdig.csproj`,`Directory.build.props`,`requirements.psd1`,`InvokeBuild`,
  `Package`/`generateBuildConfig`. `stage/`,`out/`,`obj`,`bin`.
- `PowerShellVersion='7.6'`; `CompatiblePSEditions=@('Core')`.
- `RequiredModules` `Configuration 1.6.0`,`Metadata 1.5.7`,`Yayaml 0.8.0`.
  `RequiredAssemblies=@('bin/Markdig.dll')`.
- `CopyPaths=@('bin')` + `bin/*.dll` + `Directory.build.props` + `net10.0`. **shipped-DLL fallback.**
- Markdig pinned latest; `PackageReference`; `dotnet` optional locally, required CI/release;
  `.devcontainer`; `PSDepend`.
- **`assembly-inclusion`** OpenCode skill;
  `dotnet restore`,`dotnet publish`,`dotnet package download`,`dotnet-gitversion`.
- built explicit public-only
  `FunctionsToExport`,`AliasesToExport`,`CmdletsToExport=@()`,`VariablesToExport=@()`; source `'*'`.

### Engine / domain (see respective ADRs)

- **Single pinned Markdig 1.6.0; load once; `Markdig.Signed` coexist; short names**
  ([ADR-0002](0002-pin-single-markdig-load-once.md)).
- **Minimal `MarkdigDocument`; `Set-*`/`Update-*` no `Modified`; no dirty flag**
  ([ADR-0003](0003-minimal-markdigdocument.md)).
- **`-Extensions` `[string[]]` shortcodes; pipeline reserved for files/content**
  ([ADR-0004](0004-extensions-as-markdig-shortcodes.md)).
- **`Set-MarkdownYamlFrontMatterBlock`; `Update-MarkdownYamlFrontMatterBlock` aliases;
  `PSTypeName=PSMarkdig.YamlFrontMatter`; `Mathematics`; `Remove-MarkdownYamlFrontMatterBlock`
  `SupportsShouldProcess`.** ([ADR-0008](0008-yaml-front-matter.md)).
- **Keep `Encoding`; `[File]::ReadAllText($File,$enc)`; original encoding write-back; `Export-Markdown`.**
  ([ADR-0006](0006-encoding-and-write-back.md)).
- **No `*-Markdig*` public; `ConvertTo-MarkdigObject` private.**
- **P1-4 `Update-MarkdownHeadingBlock` Setext→ATX + `-Document` open**
  ([ADR-0011](0011-setmarkdownheading-setext-and-document.md)). Naming/split resolved
  ([ADR-0013](0013-headingblock-naming-and-set-update-split.md)).

### References

- `AGENTS.md`.
- `docs/Agents/project-structure.md`. `docs/ROADMAP.md`. `docs/history/`. `docs/adr/`. `CHANGELOG.md`.
- `.opencode/skills/assembly-inclusion`. `.devcontainer`. `.github/workflows/ci.yml`. `requirements.psd1`.

## Consequences

- Keep `AGENTS.md`, this ADR, and code in sync.
- `AGENTS.md` names `Add-MarkdownListItem`,`Remove-MarkdownThematicBreakBlock` as naming *examples*, not
  shipped commands.

## Notes

This supplements `AGENTS.md`; `AGENTS.md` wins on conflict.

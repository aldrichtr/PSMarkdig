# 0007. Approved verbs; `<Verb>-Markdown<MarkdigObjectName>`; `Set-*` vs `Update-*`; `Select-*` vs `ConvertFrom/To-*`; `Export-*` vs `Write-*`; private plumbing

- Status: Accepted
- Date: 2026-12-06

## Context

Inconsistent names (`Select-FencedCodeBlock`, `Format-HeadingText`, `Convert-LineEndings`,
`Get-FileEncoding`, `*-Markdig*` public, `Write-Markdown`, `Set-MarkdownYamlFrontMatter` vs `...Block`,
`Update-MarkdownYamlFrontMatter`, `Mathmatics`, ...). `Get-Verb`. `AGENTS.md`.

## Decision (canonical, `AGENTS.md` → Conventions)

- **Approved verbs only.** `Get-Verb`; `PSUseApprovedVerbs`.
- **`<Verb>-Markdown<MarkdigObjectName>`.** literal `Markdown` + Markdig object name (`Heading`,
  `HeadingBlock`→`Heading`, `YamlFrontMatterBlock`, `FencedCodeBlock`→...).
  **One function per file; file = function name.** **Shortening aliases** `[Alias(...)]`; canonical stays;
  don't alias across verbs.
- **No `*-Markdig*` in `public/`.** `*-Markdig*` → `private/` or rename. **Markdig plumbing private**
  (`ConvertTo-MarkdigObject`, `Get-MarkdigType`, `Select-MarkdigDescendant`, `Get-MarkdigExtension`,
  `Get-MarkdigAttribute`, `Get-MarkdigPipeline`, `New-MarkdigPipeline*`, `Get-MarkdownLineEnding`,
  `Get-FileEncoding`, `Convert-LineEndings`, `Test-WindowsLineEnding`, `Import-DependentLibrary`,
  `*Completer`, ...). `MarkdigDocument` class keeps name.
- **Built module explicit public-only `FunctionsToExport`, `AliasesToExport`, `CmdletsToExport=@()`,
  `VariablesToExport=@()`.** Source `PSMarkdig.psd1` `'*'` for testing. Public = `Import-Markdown`,
  `Select-Markdown*`, `ConvertFrom-Markdown*`, `ConvertTo-Markdown*`, `Add-Markdown*`, `Set-Markdown*`,
  `Update-Markdown*`, `Remove-Markdown*`, `Write-MarkdownElement`, `Export-Markdown`.
- **`Set-*` overwrites** (target/property wholesale). **`Update-*` modifies in place** (partial
  merge/apply).
- **`Select-*` raw Markdig**; **`ConvertFrom-*`/`ConvertTo-*` convert.**
- **`Export-*` writes to a file**; **`Write-MarkdownElement`→pipeline string**; `Out-*`/`Write-Host` host.
- **`SupportsShouldProcess`** for destructive/`Remove`.

## Consequences / open

- **Resolved** ([ADR-0013](0013-headingblock-naming-and-set-update-split.md)): Heading canonical suffix is
  `HeadingBlock`; `Set-MarkdownHeading` split into `Update-MarkdownHeadingBlock` (in-place, no alias kept)
  and new `Set-MarkdownHeadingBlock` (overwrite).
- **`Set-MarkdownYamlFrontMatterBlock` requires existing front matter**; no
  `Add-MarkdownYamlFrontMatterBlock`; no `ConvertTo-MarkdownYamlFrontMatterBlock`.
- Not-yet-renamed: `Select-FencedCodeBlock`, `Convert-LineEndings`, `Get-FileEncoding`,
  `Test-WindowsLineEnding`. `Write-Markdown` (README)→`Export-Markdown`. `-Extension`→`-Extensions`.
- `Update-MarkdownYamlFrontMatterBlock` `Update-MarkdownFrontMatter`+`Update-FrontMatter` aliases.
- `Remove-MarkdownYamlFrontMatterBlock` `SupportsShouldProcess`.
- `Remove-MarkdownThematicBreakBlock`, `Add-MarkdownListItem` named as examples; not implemented.

## Notes

`ConvertFrom-*` `-Ordered`... no.

# 0008. YAML front matter: `...MarkdownYamlFrontMatterBlock`; Yayaml; `Set`/`Update`; `-Ordered`; `PSMarkdig.YamlFrontMatter`

- Status: Accepted
- Date: 2026-12-06

## Context

Markdig `[Markdig.Extensions.Yaml.YamlFrontMatterBlock]` + `YamlFrontMatterExtension`. Front-matter functions needed
consistent naming + safe round trip. `ConvertFrom-Yaml`/`ConvertTo-Yaml`/`Update-Object`/`Add-YamlFormat` from **Yayaml**.

## Decision

- **Canonical `<Verb>-MarkdownYamlFrontMatterBlock`.** `Select-`, `ConvertFrom-`, `Set-`, `Update-`, `Remove-MarkdownYamlFrontMatterBlock`.
  `Update-MarkdownFrontMatter`+`Update-FrontMatter` aliases. (`Update-MarkdownYamlFrontMatter`→`Update-MarkdownYamlFrontMatterBlock`.) 
- **`Select-MarkdownYamlFrontMatterBlock`** raw `YamlFrontMatterBlock`. 
- **`ConvertFrom-MarkdownYamlFrontMatterBlock`.** `[MarkdigDocument]` or `-Block`. **`ConvertFrom-Yaml`**; output
  `PSTypeName='PSMarkdig.YamlFrontMatter'` `[PSCustomObject]`. `-AsHashtable`. **`ConvertFrom-Yaml` no `-Ordered`, returns
  `[ordered]`.** `-Ordered` returns `[ordered]` vs `[PSCustomObject]`; `-Options['Ordered']` filtered (no-op).
  `-Options` `@{Schema;NoEnumerate}`. 
- **`Set-MarkdownYamlFrontMatterBlock` overwrites**; **`Update-MarkdownYamlFrontMatterBlock` partial-merges in place**
  (`Update-Object`). Both `SupportsShouldProcess`. **Both require existing front matter** currently. 
- **`Update-MarkdownYamlFrontMatterBlock` re-parses** synthetic `---...---` with same `Pipeline`/`Context`, splices
  `$Document.Ast`, `$nl` `Get-MarkdownLineEnding`. `Set-` same. 
- **`Remove-MarkdownYamlFrontMatterBlock`** `SupportsShouldProcess`; no-op if none. 
- **`Set-/Update-...` no `Modified`** ([ADR-0003](0003-minimal-markdigdocument.md)). 
- **`ConvertTo-MarkdownYamlFrontMatterBlock` + `Add-MarkdownYamlFrontMatterBlock`** not implemented. 

## Consequences

- `RequiredModules` `Yayaml 0.8.0`,`Metadata`,`Configuration`. `Add-YamlFormat`,`ConvertTo-Yaml`,`Update-Object`. 
- `yaml`/`YamlFrontMatter` shortcode; `YamlFrontMatterRoundtripRenderer`. 

## Notes

`PSTypeName=PSMarkdig.YamlFrontMatter`. 

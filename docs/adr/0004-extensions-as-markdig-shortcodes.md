# 0004. `-Extensions` = `[string[]]` Markdig shortcodes; `+`-joined; no `MarkdownExtensionInfo`

- Status: Accepted
- Date: 2026-12-06

## Context

`-Extensions` originally required `[PSTypeName('PSMarkdig.MarkdownExtensionInfo')]` objects from `Get-MarkdigExtension`
while `Import-Markdown` typed `[string[]]`; README used `-Extension 'advanced+yaml'`. Pipeline binding conflicts
(`[string[]]` vs object). Markdig itself takes a `+`-separated shortcode string to `[Markdig.MarkdownExtensions]::Configure`.

## Decision

- **`-Extensions` `[string[]]`, Markdig shortcodes only** (`pipetables`, `yaml`, `advanced`, `advanced+yaml`, ...).
- `+`-joined accepted; `'pipetables','yaml'`; `'pipetables+yaml'`; `'advanced+yaml'`. Split on `+`, trim, rebuild `a+b+c`. 
- **No `MarkdownExtensionInfo` / `[PSTypeName]`**; **pipeline reserved for files/content.** 
- **`Import-Markdown`, `ConvertTo-MarkdigObject`, `New-MarkdigPipeline` all agree.** 
- If `-Extensions` omitted → opinionated **default all-on** list (`Mathematics`, `PipeTables`, `YamlFrontMatter`,
  `GenericAttributes` last, ...; `Mathmatics`→`Mathematics`); `Write-Warning` when a wanted extension isn't found. 
- `Get-MarkdigExtension` (private) can *list*; output `PSTypeName='PSMarkdig.MarkdownExtensionInfo'`; `ShortCode`. 

## Consequences

- `README` `-Extensions`, not `-Extension`. 
- Custom Markdig `IMarkdownExtension` instances aren't passed via `-Extensions` (shortcodes only). 

## Notes

`-Extensions 'advanced+yaml'`. 

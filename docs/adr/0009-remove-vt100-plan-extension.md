# 0009. Remove broken `-AsVT100Encoded`; plan proper Markdig VT100 extension

- Status: Accepted (removal); Proposed (extension) 
- Date: 2026-12-06

## Context

`Write-MarkdownElement -AsVT100Encoded` used PowerShell `Microsoft.PowerShell.MarkdownRender.VT100Renderer`, compiled
against **`Markdig.Signed 0.44.0`**, while PSMarkdig loads **unsigned Markdig 1.6.0** ([ADR-0002](0002-pin-single-markdig-load-once.md)).
`VT100Renderer.Write(...)` gets `ObjectRenderers` element type mismatch / `Markdig.Syntax.*` ambiguity; can't consume
our AST. Broken. 

## Decision

- **Remove `Write-MarkdownElement -AsVT100Encoded`.** `Write-MarkdownElement` **round-trip only** (`RoundtripRenderer`
  + `YamlFrontMatterRoundtripRenderer` + `-RenderLinkReferences`). 
- **Keep `Show-Markdown`.** console. 
- **Plan custom Markdig `IMarkdownExtension` + renderer** for **VT100 / styled ANSI terminal output** (`VT100Renderer`),
  built against our Markdig; relates to custom extensions + write-back + `Export-*`. 

## Consequences

- No VT100 in `Write-MarkdownElement`. 
- Roadmap "VT100 / terminal output (extension)." 
- `Show-Markdown` still uses `Markdig.Signed`. 

## Notes

PR #25. 

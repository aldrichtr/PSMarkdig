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

## Candidate reference (saved 2026-12-06; not scheduled; not implemented)

- **Source:** <https://github.com/PowerShell/MarkdownRender>. PowerShell `Microsoft.PowerShell.MarkdownRender`; **MIT.** 
- **NuGet.** `IsPackable=true`; repo README: *"This repository is for the NuGet package `Microsoft.PowerShell.MarkdownRender`."* 
  Package id `Microsoft.PowerShell.MarkdownRender`. Used by `Show-Markdown` / `ConvertFrom-Markdown`. **NuGet.org availability
  + version not checked.** 
- **Renderer pieces.** `VT100Renderer`, `VT100ObjectRenderer`, `VT100EscapeSequences`. `VT100Renderer : TextRendererBase<VT100Renderer>`;
  ctor `(TextWriter, PSMarkdownOptionInfo)`. Registers `HeaderBlock`, `ParagraphBlock`, `LeafInline`, `LineBreak`, `CodeInline`,
  `FencedCodeBlock`, `EmphasisInline`, `LinkInline`, `ListBlock`, `ListItemBlock`, `QuoteBlock`. 
- **`.csproj`.** `netstandard2.0`. **`Markdig.Signed` `0.31.0`, `PrivateAssets=All`.** Assembly `Microsoft.PowerShell.MarkdownRender`.
  `PSMarkdownOptionInfo`. 
- **Our mismatch.** PSMarkdig uses **unsigned `Markdig` `1.6.0`.** Source package targets **`Markdig.Signed`, older version**;
  **can't drop in** against unsigned Markdig `1.6.0`. 
- **Possible later paths.** 
  1. Add **`Microsoft.PowerShell.MarkdownRender`** NuGet + use `VT100Renderer`, *if* `Markdig.Signed` + `Markdig` can't
     conflict; **separate render pass** vs shared `RoundtripRenderer`. Verify **Markdig version, type identity, `ObjectRenderers`,
     `PSMarkdownOptionInfo`, TFM (`netstandard2.0`→`net10.0`), signed/unsigned, runtime `Markdig.Signed` version**. 
     **[`assembly-inclusion`](../../.opencode/skills/assembly-inclusion/SKILL.md).** 
  2. **Adapt source** `VT100Renderer`,`VT100ObjectRenderer`,`VT100EscapeSequences`,renderers + `VT100EscapeSequences` 
     styling config + `PSMarkdownOptionInfo` against **Markdig `1.6.0`.** 
- **Alternative recall:** removed `-AsVT100Encoded` couldn't reuse `Microsoft.PowerShell.MarkdownRender.VT100Renderer`
  as-is; plan proper `IMarkdownExtension`. 

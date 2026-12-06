# 0001. Wrap Markdig's AST + pipeline; don't reimplement CommonMark

- Status: Accepted
- Date: 2026-12-06

## Context

PSMarkdig aims to let users work with Markdown *programmatically*: parse to an AST, inspect/select/modify
nodes, and render back. Reimplementing a CommonMark parser + writer in PowerShell would be huge and risky.
`docs/ROADMAP.md` originally says "Wrap `Markdig` parser, pipeline, and context."

## Decision

Use **[Markdig](https://github.com/xoofx/markdig)** as the parsing/rendering engine. PSMarkdig is a thin
PowerShell layer:

- `[Markdig.Syntax.MarkdownDocument]` AST produced by `[Markdig.Parsers.MarkdownParser]::Parse(content, pipeline, context)`.
- `[Markdig.MarkdownPipeline]` (+ `[Markdig.MarkdownPipelineBuilder]`) for extensions; `[Markdig.Parsers.MarkdownParserContext]`.
- **Render back** with Markdig's `[Markdig.Renderers.Roundtrip.RoundtripRenderer]` (+ `YamlFrontMatterRoundtripRenderer`),
  not a hand-written writer. 
- `Select-*` returns raw Markdig `[Markdig.Syntax.MarkdownObject]`s; `ConvertFrom-*`/`ConvertTo-*` convert. 

See `source/PSMarkdig/private/Parser/ConvertTo-MarkdigObject.ps1`, `source/PSMarkdig/public/Output/Write-MarkdownElement.ps1`,
[ADR-0002](0002-pin-single-markdig-load-once.md).

## Consequences

- We inherit Markdig's correctness and extensions; we don't track CommonMark changes. 
- We inherit Markdig quirks (e.g. `MarkdownDocument` implements `IEnumerable`; YAML renderer ordering bug
  `xoofx/markdig#579`; `RoundtripRenderer` drops link refs unless `-RenderLinkReferences`). 
- Future custom extensions = Markdig `IMarkdownExtension` + renderer (e.g. VT100, [ADR-0009](0009-remove-vt100-plan-extension.md)). 

## Alternatives considered

Hand-written parser/renderer; wrapping `ConvertFrom-Markdown` (PowerShell `Markdig.Signed`). Rejected.

## Notes

`docs/ROADMAP.md` "Custom extensions" note (wikilinks, tags, ...) builds on this.

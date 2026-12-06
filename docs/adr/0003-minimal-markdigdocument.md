# 0003. Minimal `MarkdigDocument` wrapper; removed `LineEnding`/`Modified`/`Extensions`/`ParsedAt`/`Metadata`

- Status: Accepted
- Date: 2026-12-06

## Context

PowerShell unrolls `[IEnumerable]` on the pipeline. `[Markdig.Syntax.MarkdownDocument]` implements `IEnumerable`,
so it can't be piped naturally. Earlier `MarkdigDocument` carried many PSMarkdig-only extras. User decision:
*"As long as the original pipeline, extensions, and context travel with the object so rendering or reparsing
have what they need we can remove all the extras."* 

## Decision

`source/PSMarkdig/classes/MarkdigDocument.ps1`, `classes/*.ps1`, **deliberately minimal**:

```
[Markdig.Syntax.MarkdownDocument]      $Ast
[Markdig.MarkdownPipeline]             $Pipeline   # Pipeline.Extensions, TrackTrivia, PreciseSourceLocation, ...
[Markdig.Parsers.MarkdownParserContext] $Context
[string]                               $Path       # $null for -Content
[System.Text.Encoding]                 $Encoding = [Text.Encoding]::UTF8   # source-file encoding + BOM; KEPT
```

- **Prevents pipeline unrolling**; piped naturally between `*-Markdown*`. 
- **Preserve rendering + reparsing:** `Ast`, `Pipeline`, `Pipeline.Extensions`, `Context`, `TrackTrivia`,
  `PreciseSourceLocation`; `Path`. 
- **Removed:** `LineEnding` (→ `Get-MarkdownLineEnding`, [ADR-0005](0005-line-endings.md)); `Modified` +
  `MarkModified()` (half-implemented dirty flag; nothing re-parses; `Set/Add/Remove/Update-*` no longer set it;
  no `Export-Markdown` dirty-check); `Extensions` (duplicate of `Pipeline.Extensions`); `ParsedAt`; `Metadata`. 
- **Keep `Encoding`.** 
- `PSTypeName`... n/a. **`@()`.** `IEnumerable` caution retained. 

## Consequences

- No dirty tracking; callers re-render/re-parse explicitly. 
- `Set-MarkdownHeading` `-Document` still needed for AST containment; P1-4 optional-`-Document` via
  `SetData`/`GetData` ([ADR-0011](0011-setmarkdownheading-setext-and-document.md)) — **not** for `Modified`. 
  Its comment "mark dirty" is stale. 
- `Markdig.Extensions.*` (`YamlFrontMatterBlock`, `Pipeline.Extensions`, `IMarkdownExtension`, `MathExtension`, ...)
  unaffected; only `MarkdigDocument.Extensions` dropped. 
- `Metadata` **module** `RequiredModules` unaffected. 

## Notes

PR #27. `Ast,Context,Encoding,Path,Pipeline`. `Set-MarkdownYamlFrontMatterBlock`/`Update-MarkdownYamlFrontMatterBlock`
re-parse + splice `$Document.Ast`. 

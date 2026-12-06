# 0005. Line endings: rely on Markdig `NewLine`/trivia; `Get-MarkdownLineEnding`; remove `LineEnding`

- Status: Accepted
- Date: 2026-12-06

## Context

PSMarkdig `MarkdigDocument.LineEnding` duplicated info Markdig already tracks. With `TrackTrivia=$true` +
`PreciseSourceLocation=$true`, `[Markdig.Syntax.MarkdownObject]`/`Block` has `[Markdig.Helpers.NewLine] NewLine`
(`None|LineFeed|CarriageReturn|CarriageReturnLineFeed`). CRLF fidelity in parsing/joining needed care
(`ConvertTo-MarkdigObject` join, `[File]::ReadAllText`, no re-normalization on render). YAML re-emit needed `$nl`.

## Decision

- **Remove `MarkdigDocument.LineEnding`.** Don't scan/sniff; don't recompute. 
- **Private `Get-MarkdownLineEnding`.** `[MarkdigDocument]|[Markdig.Syntax.MarkdownObject]`, pipeline, `-Default [NewLine]::LineFeed`;
  returns `[Markdig.Helpers.NewLine]`; scans self + `Select-MarkdigDescendant`, first non-`None`; short names;
  unwrap `MarkdigDocument.Ast`; `@()` (`.Ast` `IEnumerable` unroll). 
- **Consumers** `Add-MarkdownHeading`, `Set-MarkdownYamlFrontMatterBlock`, `Update-MarkdownYamlFrontMatterBlock`,
  `Export-Markdown`, ... use it. `Set-`/`Update-` still honor explicit `LineEnding` **parameters** where they exist
  (that's not `MarkdigDocument.LineEnding`). 
- **Markdig `NewLine`/trivia preserved** end-to-end; **`Export-Markdown` no re-normalization**. 
- Separate **`Convert-LineEndings`** (private): convert *files* to LF/CRLF in place. 
- `Update-MarkdownYamlFrontMatterBlock` `$nl`: CRLF/CR/LF. 

## Consequences

- Roadmap `$Document.LineEnding` → `Get-MarkdownLineEnding`. 
- `Export-Markdown` docs say `LineEnding` removed. 
- `Convert-To-Markdown...`... n/a. 

## Notes

`Markdig.Helpers.NewLine`. 

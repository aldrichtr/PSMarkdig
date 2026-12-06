# 0006. Encoding detection + original-encoding write-back; `Export-Markdown`

- Status: Accepted 
- Date: 2026-12-06

## Context

Original `MarkdigDocument` carried `Encoding` but `Import-Markdown` read `[File]::ReadAllText($File)`, detected
`$encoding` but didn't use it; `$encoding` not reset; `Get-FileEncoding` could `return $null`. Write-back needs
original `Path` + `Encoding`. `P1-2`. 

## Decision

- **`Get-FileEncoding`.** `[System.Text.Encoding]`; BOM (UTF-8/16/32, UTF-7?); valid-UTF-8 re-encode check; ASCII;
  **never `$null`**; UTF-8-no-BOM fallback; `catch`. `$result.Encoding`. 
- **`Import-Markdown`.** **`[File]::ReadAllText($File, $encoding)`.** reset `$encoding=$null` per file; safe
  `[Text.Encoding]::UTF8` fallback if `$null`. `$result.Encoding`. `using namespace System.IO`. 
- **`MarkdigDocument.Encoding` kept** ([ADR-0003](0003-minimal-markdigdocument.md)). 
- **`Export-Markdown`.** writes `[MarkdigDocument]`; `-Path`/`$Document.Path`; **original `Encoding` (incl. BOM)**
  or `-Encoding`; `[IO.File]::WriteAllText($full,$markdown,$enc)`; `Write-MarkdownElement` render; `-WhatIf/-Confirm`;
  `-PassThru`; create dirs; `-RenderLinkReferences`. `Export-*`=file. 
- **Line endings** not re-normalized ([ADR-0005](0005-line-endings.md)). 

## Consequences

- `Export-Markdown` + `$Document.Encoding` + `Get-FileEncoding` never-`$null` + round-trip tests: **done** (PR #28). 
- **P1-2 reading applied** (`fix/p1-2-encoding-read`): `[File]::ReadAllText($File,$encoding)`; `$encoding=$null` reset;
  `UTF8` fallback; tests incl. UTF-16(BOM) + multi-file no-carryover; **175/0/1**. `AGENTS.md` `[File]::ReadAllText($File,$enc)`
  matches. `Get-FileEncoding` `-Path`. 
- **Correction note:** commit `72892da` message claimed P1-2 but `git show --stat` didn't modify `Import-Markdown.ps1`
  (reading was bare `ReadAllText`); a roadmap-only sync noted this; now fixed in code. 
- **.NET `ReadAllText(path,enc)` still detects BOM;** `Get-FileEncoding` independently detects BOM. **UTF-16 no-BOM**
  + non-UTF8 no-BOM rely on `Get-FileEncoding` heuristics. 

## Follow-up (roadmap)

Full `Import→modify→Export→re-import→compare`. 

## Notes

`System.Text.Encoding`; `UTF8Encoding($false)`; BOM. 

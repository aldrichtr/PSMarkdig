# 0006. Encoding detection + original-encoding write-back; `Export-Markdown`

- Status: Accepted (decision); **reading partially applied** (P1-2 open) 
- Date: 2026-12-06

## Context

Original `MarkdigDocument` carried `Encoding` but `Import-Markdown` read `[File]::ReadAllText($File)`, detected
`$encoding` but didn't use it; `$encoding` not reset; `Get-FileEncoding` could `return $null`. Write-back needs
original `Path` + `Encoding`. `P1-2`. 

## Decision (intended / partly implemented)

- **`Get-FileEncoding`.** `[System.Text.Encoding]`; BOM (UTF-8/16/32, UTF-7?); valid-UTF-8 re-encode check; ASCII;
  **never `$null`**; UTF-8-no-BOM fallback; `catch`. `$result.Encoding`. 
- **`Import-Markdown`.** read with detected encoding; reset per file; safe UTF-8 fallback. *(See Consequences.)* 
- **`MarkdigDocument.Encoding` kept** ([ADR-0003](0003-minimal-markdigdocument.md)). 
- **`Export-Markdown`.** writes `[MarkdigDocument]`; `-Path`/`$Document.Path`; **original `Encoding` (incl. BOM)**
  or `-Encoding`; `[IO.File]::WriteAllText($full,$markdown,$enc)`; `Write-MarkdownElement` render; `-WhatIf/-Confirm`;
  `-PassThru`; create dirs; `-RenderLinkReferences`. `Export-*`=file. 
- **Line endings** not re-normalized ([ADR-0005](0005-line-endings.md)). 

## Consequences — **honest status**

- `Export-Markdown` + `$Document.Encoding` + `Get-FileEncoding` never-`$null` + round-trip tests: **done** (PR #28). 
- **P1-2 reading NOT fully done.** `Import-Markdown` currently uses **`[File]::ReadAllText($File)`** (not
  `ReadAllText($File, $encoding)`); **no `$encoding` reset**; **no explicit UTF-8 fallback** in `Import-Markdown`.
  UTF-16 test passes via .NET **BOM auto-detection**, not `$encoding`. Commit `72892da` message overstated; its
  `git show --stat` didn't modify `Import-Markdown.ps1`. **`AGENTS.md` `[File]::ReadAllText($File,$enc)` not matched.**
  Roadmap keeps P1-2 `[ ]`. 
- `AGENTS.md` says `MarkdigDocument.Encoding` stored + used; actual reading relies on .NET BOM + `$result.Encoding` for write-back. 

## Follow-up (roadmap)

Apply `[File]::ReadAllText($File, $encoding)` + `$encoding=$null` reset + `UTF8` fallback + tests (incl. UTF-16-no-BOM,
multi-file reset). Full `Import→modify→Export→re-import→compare`. 

## Notes

`System.Text.Encoding`; `UTF8Encoding($false)`; BOM. 

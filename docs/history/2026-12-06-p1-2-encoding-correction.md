# Correction: P1-2 `Encoding` — "fixed" claim was wrong, then actually fixed

Earlier narrative (commit `72892da` message + checkpoint + a prior roadmap sync) claimed P1-2 reading was
done, then a review found it **wasn't** (`git show 72892da --stat`: `Import-Markdown.ps1` unmodified;
`[File]::ReadAllText($File)`; no reset; no fallback). **Fixed on `fix/p1-2-encoding-read`** (PR #30).
`Import-Markdown`'s `AsPath` loop now:

- **`$encoding = $null` reset per file**;
- detect `$encoding = $File | Get-FileEncoding` (never `$null`);
- **`if ($null -eq $encoding) { $encoding = [Text.Encoding]::UTF8 }`** fallback;
- **`Content = [File]::ReadAllText($File, $encoding)`.**

`$result.Encoding = $encoding`. `AGENTS.md` `[File]::ReadAllText($File,$enc)` matches.
**.NET `ReadAllText(path, enc)` still detects BOM;** `Get-FileEncoding` independently detects BOM.
**`Get-FileEncoding` `-Path`** (not `-FilePath`, despite `.PARAMETER FilePath`).

Tests **175/0/1** incl. UTF-16(BOM) + multi-file no-carryover. Stale `Write-Debug "Parsing '$"` fixed.
`.DESCRIPTION` "line-ending metadata" removed. **Remaining caveat:** UTF-16 **no-BOM** + non-UTF8 no-BOM
rely on `Get-FileEncoding` heuristics.

See [ADR-0006](../adr/0006-encoding-and-write-back.md), [docs/ROADMAP.md](../ROADMAP.md) Bugs section
(P1-2 line), PR #30.

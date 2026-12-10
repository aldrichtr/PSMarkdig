# `MarkdigElement` ListItem retrofit, two bugs found, doc audit

Follow-up to [ADR-0015](../adr/0015-markdigelement-wrapper-for-enumerable-elements.md): after
`MarkdownListBlock`'s retrofit landed, `MarkdownListItemBlock` (7 functions/files) was retrofitted the same
way in a single Group-mode run and merged as PR #48 (`690ba2e`). Two previously-undetected bugs surfaced
during that work and the documentation audit that followed; both are recorded here rather than just in the
PR description, since neither is a "current state" fact for `docs/ROADMAP.md` nor a design decision for
`docs/adr/`.

## Bug 1: case-insensitive variable shadowing silently reassigned a typed parameter

In `ConvertFrom-`, `Remove-`, `Set-`, and `Update-MarkdownListItemBlock.ps1`, the unwrap line was written as

```powershell
param([MarkdigElement]$ListItem)
process {
  $listItem = $ListItem.Element   # intended as a new local; PowerShell sees $listItem == $ListItem
  $listItem.Remove()
}
```

PowerShell variable names are case-insensitive, so `$listItem` *is* `$ListItem` - the line reassigns the
typed parameter itself with the raw `Markdig.Syntax.ListItemBlock`, not a new local. Any later use of
`$ListItem` as a `[MarkdigElement]` (e.g. `$ListItem.Document` for a `-PassThru` rewrap) then throws
`Cannot convert the "Markdig.Syntax.ListItemBlock" value ... to type "MarkdigElement"` at runtime - a real
functional bug, not a style nit. Fixed by renaming the local to `$rawItem` in all four files (including
downstream references, e.g. `Get-MarkdigListItemTask -ListItem $listItem` and
`[MarkdigElement]::new($listItem, ...)` in `Update-MarkdownListItemBlock.ps1`). Documented as a named
pitfall in the new "`MarkdigElement` unwrap/rewrap" idiom,
[docs/Agents/style-guide.md](../Agents/style-guide.md).

## Bug 2: a comment-help body line starting with `.Word` wipes `.SYNOPSIS`

Found while regenerating `docs/PSMarkdig/*.md` for the List/ListItem functions (14 functions had no platyPS
docs at all - that workflow step was never run after either Group merged). PlatyPS emitted
`{{ Fill in the Synopsis }}` for `ConvertFrom-MarkdownListBlock` even though its `.SYNOPSIS` was present and
correctly formatted. `Get-Help ConvertFrom-MarkdownListBlock` independently confirmed the synopsis was
empty - not a PlatyPS-side rendering bug, but PowerShell's own `FunctionDefinitionAst.GetHelpContent()`
failing to parse the comment block. Bisected to one `.DESCRIPTION` line that, mid-paragraph, happened to
start with `.Content directly - PowerShell resolves ...`: a body line beginning with (whitespace +) `.` + a
letter is parsed as an unrecognized help keyword tag, which corrupts the entire comment-help block,
including the `.SYNOPSIS` already parsed above it - silently, no error or warning. Fixed by rewording that
line in `source/PSMarkdig/public/Element/List/ConvertFrom-MarkdownListBlock.ps1` to not lead with a bare
`.Content`. Swept every other public function's comment-help for the same shape; no other occurrences found.
Documented as pitfall 6 in `.opencode/skills/platyps-docs/SKILL.md`.

## Documentation audit

Prompted by the user ("let's take a beat to ensure all the documentation is updated and complete") after
PR #48 merged. Findings and fixes:

- `docs/PSMarkdig/*.md` was missing all 14 List/ListItem function docs (never generated) - regenerated via
  the `platyps-docs` skill workflow; 39 files total now (was 25).
- `docs/ROADMAP.md`'s "Last reconciled" banner and "Current state" section predated the
  FencedCodeBlock/List/ListItem/MarkdigElement work (referenced `main` PRs "#20-#28", a stale test count,
  and an Elements list missing three Groups) - updated to the current state (`main` at `690ba2e`, 435 tests
  passing, full Elements list, `MarkdigElement`/ADR-0015 cross-reference). The detailed per-Topic checkboxes
  further down were already current; only the summary section had drifted.
- `docs/Agents/style-guide.md` gained a new idiom, "`MarkdigElement` unwrap/rewrap", covering both the
  intended shape and Bug 1 above as its "Don't."
- `.opencode/skills/platyps-docs/SKILL.md` gained pitfall 6 (Bug 2 above) and its description line was
  updated to mention it.

Test count referenced above: `435 passed / 0 failed / 0 skipped` via
`run-one-test.ps1 -Path tests/PSMarkdig` (up from 421 before the platyPS doc regeneration added 14 more
`PlatyPSDocs.Tests.ps1` schema-validation cases for the newly-generated files).

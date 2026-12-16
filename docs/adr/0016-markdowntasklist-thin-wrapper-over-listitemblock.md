# 0016. `MarkdownTaskList` as a thin wrapper over `MarkdownListItemBlock`

- Status: Accepted
- Date: 2026-12-15
- Deciders: aldrichtr (via agent session)

## Context

A markdown task-list item (`- [ ] foo` / `- [x] foo`) is **not a distinct Markdig AST node type**. Markdig's
`TaskLists` extension does not introduce a `TaskListItemBlock` or similar; instead, a task item is an
ordinary `Markdig.Syntax.ListItemBlock` whose paragraph's inline content happens to contain a
`Markdig.Extensions.TaskLists.TaskList` inline (the checkbox) alongside the literal text - see
`source/PSMarkdig/private/Element/Get-MarkdigListItemTask.ps1`, which finds that inline by walking a
`ListItemBlock`'s descendants, returning `$null` when there is none.

The already-merged `MarkdownListItemBlock` Group (PR #45, 7 functions under
`source/PSMarkdig/public/Element/ListItem/`) fully supports creating, reading, updating, and overwriting
task items via `-TaskList`/`-Checked`/`-Unchecked` parameters on
`Select-`/`Add-`/`Set-MarkdownListItemBlock` and `-Checked`/`-Unchecked` on `Update-MarkdownListItemBlock`.
There is no missing AST capability to build - the only open item (`docs/ROADMAP.md`, "MarkdownTaskList") is
an **ergonomics** gap: today, a caller who wants to work with task-list items specifically must know that a
task item is "really" a `ListItemBlock`, pass `-TaskList` explicitly on every call that creates or
overwrites one, and reach for `Get-MarkdigListItemTask`-shaped logic (or `-Checked`/`-Unchecked` filters) to
tell task items apart from plain ones.

## Decision

Implement `*-MarkdownTaskList` (`source/PSMarkdig/public/Element/TaskList/`, 7 functions:
`Select-`/`Add-`/`Remove-`/`Update-`/`Set-`/`ConvertFrom-`/`ConvertTo-MarkdownTaskList`) as a
**thin convenience layer over the corresponding `*-MarkdownListItemBlock` function**, not as independent AST
manipulation code:

- Each function (except `ConvertFrom-MarkdownTaskList`, see below) genuinely **calls** its
  `*-MarkdownListItemBlock` counterpart internally - `Select-MarkdownTaskList` calls
  `Select-MarkdownListItemBlock -TaskList`, `Add-MarkdownTaskList` calls
  `Add-MarkdownListItemBlock -TaskList`, `Set-MarkdownTaskList` calls `Set-MarkdownListItemBlock -TaskList`,
  `Remove-MarkdownTaskList` calls `Remove-MarkdownListItemBlock`, `Update-MarkdownTaskList` calls
  `Update-MarkdownListItemBlock`, `ConvertTo-MarkdownTaskList` calls
  `ConvertTo-MarkdownListItemBlock -TaskList`. None of them re-implement `ListItemBlock`/`TaskList` inline
  manipulation.
- `-TaskList` is never exposed as a parameter on the wrapper - it's always passed through implicitly, since
  the whole point of calling a `*-MarkdownTaskList` function is "this is/should be a task-list item." A
  caller writes `Add-MarkdownTaskList -List $list -Text 'Buy milk'` instead of
  `Add-MarkdownListItemBlock -List $list -Text 'Buy milk' -TaskList`.
- Parameters that name the item itself are renamed to the task-list vocabulary where that reads better:
  `-ListItem` -> `-TaskItem` on `Remove-`/`Update-`/`Set-`/`ConvertFrom-MarkdownTaskList`. `-List`/`-Text`/
  `-Checked`/`-Unchecked`/`-Document`/`-PassThru`/`-Position` keep their `ListItemBlock` names and meanings
  unchanged - there was no vocabulary mismatch to fix there.
- **`Set-MarkdownTaskList` always keeps the checkbox.** `Set-MarkdownListItemBlock` removes an item's
  checkbox entirely when `-TaskList` is omitted (full overwrite semantics, including "maybe make it a task
  item, maybe not"). `Set-MarkdownTaskList` has no such ambiguity to offer - it always passes `-TaskList`
  through, so the checkbox persists across the overwrite and only its checked state and text change.
- **`Remove-MarkdownTaskList` warns, but does not block, on a non-task item.** Given a `-TaskItem` with no
  checkbox, it writes a `Write-Warning` and still removes the item (matching
  `Remove-MarkdownListItemBlock`'s own unconditional-removal behavior underneath), rather than throwing.
  This follows this project's existing pattern of treating "wrong kind of item for this verb" as non-fatal
  feedback (see `Update-MarkdownListItemBlock`'s `Write-Debug` no-op when `-Checked`/`-Unchecked` is given a
  plain item) - escalated here to a warning rather than debug-only output because removal is destructive
  regardless of the checkbox state, unlike a flag that simply has no effect.
- **`ConvertFrom-MarkdownTaskList` returns a structured object, not a flat string.** This is the one place
  this Group's shape genuinely diverges from `ConvertFrom-MarkdownListItemBlock`, which returns the item's
  text as a single string with the checkbox rendered back into it as literal `"[x] "`/`"[ ] "` markdown
  source. That's the right shape for "give me back something render-shaped," but it forces every caller who
  wants the checked state as a `[bool]` to parse the string themselves. `ConvertFrom-MarkdownTaskList`
  returns `[PSCustomObject]@{ Text = ...; Checked = [bool]/$null }` (`PSTypeName 'PSMarkdig.TaskListItem'`,
  following the existing `PSMarkdig.YamlFrontMatter`/`PSMarkdig.MarkdownExtensionInfo` convention for typed
  output) - `Text` has the checkbox marker stripped out, and `Checked` is a real `$true`/`$false`. When the
  given item has no checkbox, `Checked` is `$null` (not `$false`) to distinguish "not a task item at all"
  from "an unchecked task item," with a `Write-Warning` for the same reason as `Remove-MarkdownTaskList`
  above. This function still walks the same paragraph-inline tree `ConvertFrom-MarkdownListItemBlock` does
  (link recreation, `-NoLink`, trailing-line-break skip) rather than delegating to it, since there's no
  flat-string intermediate to delegate through once the checkbox needs to come back out as a typed property
  instead of literal text.

## Consequences

- Callers get task-list-shaped ergonomics (`Add-MarkdownTaskList -Text 'Buy milk' -Checked`) without ever
  passing `-TaskList` or knowing a task item is "really" a `ListItemBlock` - the stated goal of this Group.
- Any future bug fix or behavior change to `*-MarkdownListItemBlock`'s task-item handling (trivia, line
  breaks, `TaskList.Checked` semantics, roundtrip-render limitations) automatically propagates to
  `*-MarkdownTaskList`, since 6 of the 7 functions call through rather than duplicate logic. There is
  exactly one place task-item AST manipulation is implemented: `ListItem`'s own functions plus
  `Get-MarkdigListItemTask`.
- `ConvertFrom-MarkdownTaskList`'s output shape is a deliberate, documented exception to "just call the
  `ListItemBlock` function" - its whole value proposition is a typed `Checked` instead of marker text, which
  categorically can't be produced by calling a function that returns a flat string. This is the one function
  in the Group with real logic of its own (the paragraph-inline walk), not pure delegation.
- Markdig's pre-existing lack of a `RoundtripRenderer` for `Markdig.Extensions.TaskLists.TaskList` (noted in
  `Add-MarkdownListItemBlock.ps1`'s `.DESCRIPTION`) applies identically here - `Write-MarkdownElement` still
  won't round-trip a task item's `[ ]`/`[x]` marker back out. Not introduced or worsened by this Group;
  `Select-`/`ConvertFrom-MarkdownTaskList` still read the in-AST `Checked` state correctly.
- `*-MarkdownTaskList` functions reuse `MarkdigElement` (ADR-0015) exactly as `*-MarkdownListItemBlock`
  does, since the underlying object being wrapped (`ListItemBlock`) is unchanged - no new wrapper type
  needed.

## Alternatives considered

- **Independent AST manipulation for task items**, duplicating `*-MarkdownListItemBlock`'s
  trivia/line-break/checkbox-splicing logic under a `TaskList`-specific implementation. Rejected: doubles
  the surface area that has to stay correct for the exact same underlying AST shape, and any future fix to
  one Group would need to be manually ported to the other - exactly the maintenance burden a thin wrapper
  avoids.
- **`ConvertFrom-MarkdownTaskList` delegating to `ConvertFrom-MarkdownListItemBlock` and regex-parsing the
  `[x]`/`[ ]` back out of the returned string.** Rejected as needlessly fragile (parsing back out of literal
  markdown syntax that this function exists specifically to let callers avoid parsing) when the real
  `Markdig.Extensions.TaskLists.TaskList.Checked` value is already sitting on the AST, one call to
  `Get-MarkdigListItemTask` away.
- **Throwing (terminating error) instead of warning in
  `Remove-MarkdownTaskList`/`ConvertFrom-MarkdownTaskList` when given a non-task item.** Rejected as
  inconsistent with this project's existing soft-failure pattern for "wrong kind of item for this verb"
  (`Update-MarkdownListItemBlock`'s no-op case) - a non-task item is a caller mistake worth surfacing, not a
  hard error that stops a pipeline of otherwise-valid items.

## Notes

Implemented alongside `docs/ROADMAP.md`'s `MarkdownTaskList` Group, all 7 functions in one PR (#52), per the
`roadmap-topic` skill's Group mode.

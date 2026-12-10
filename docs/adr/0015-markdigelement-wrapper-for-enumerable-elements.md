# 0015. `MarkdigElement` wrapper for enumerable Markdig block/inline types

- Status: Accepted
- Date: 2026-12-09
- Deciders: aldrichtr (via agent session)

## Context

PowerShell enumerates (unrolls) any `[IEnumerable]` value wherever it crosses an "unroll point" - a
function's output stream, the pipe operator (`|`), `@(...)`, `foreach`. `Markdig.Syntax.MarkdownDocument`
has exactly this problem and was solved once, early, by [ADR-0003](0003-minimal-markdigdocument.md): wrap it
in `MarkdigDocument` (`source/PSMarkdig/classes/MarkdigDocument.ps1`), a plain, non-enumerable class, so it
can be piped and assigned like any other object without ever being unrolled.

The `MarkdownListBlock` and `MarkdownListItemBlock` Groups hit the *same* underlying problem for
`Markdig.Syntax.ListBlock` and `Markdig.Syntax.ListItemBlock` - both are `ContainerBlock`, i.e.
`IList<Block>`, i.e. themselves `IEnumerable` - but instead of reusing the wrapper approach, each Group
independently rediscovered the hazard and patched around it in place, at the point each function emits or
receives the raw Markdig object:

- [ADR-0014](0014-comma-wrap-enumerable-single-matches.md) comma-wraps (`,$item`) every re-emission of a
  possibly-scalar enumerable value, applied independently in `Select-MarkdigDescendant` plus every
  `Select-`/`Add-`/`Remove-`/`Set-`/`Update-`/`ConvertTo-MarkdownList(Item)Block` function that captures
  such a value into a variable before re-emitting it - 11 files as of this writing, each with its own
  near-duplicate comment explaining the same hazard.
- Even with every emission site guarded, ADR-0014's own "Consequences" section documents an unfixable
  residual hole: a caller that holds a correctly-scalar `ListBlock`/`ListItemBlock` in a variable and then
  pipes it (`$list | Remove-MarkdownListBlock`) gets it unrolled at the pipe operator itself, before the
  receiving function ever runs. This cannot be fixed on the receiving side - it is standard PowerShell pipe
  semantics acting on the caller's own variable. The only mitigations are caller discipline (bind via a
  named parameter, or keep it in an unbroken pipeline chain) - easy to get wrong, and specifically caused
  one of the `MarkdownListItemBlock` Group's own tests to fail (`$list | Select-MarkdownListItemBlock`
  silently returned 1 unrolled child instead of all 3 items of the scoped list; fixed by changing the test
  to `Select-MarkdownListItemBlock -Element $list`).
- The project's own backlog (`docs/ROADMAP.md`, "Markdown Elements" - `MarkdownContainerBlock`,
  `MarkdownTable`, `MarkdownTableRow`, `MarkdownQuoteBlock`, `MarkdownFootnoteGroup`, ...) lists roughly
  fifty more Markdig types yet to get their own Group, several of which are themselves
  `ContainerBlock`/`ContainerInline` subclasses and so share the exact same hazard. Continuing ADR-0014's
  approach means re-deriving and re-documenting the same workaround in every future Group, forever, with the
  same unfixable pipe-operator hole each time.

## Decision

Introduce one small, deliberately minimal, non-enumerable wrapper class - `MarkdigElement`
(`source/PSMarkdig/classes/MarkdigElement.ps1`) - reused for **every** Markdig block/inline type that is
itself enumerable (`ContainerBlock`, `ContainerInline`, and any other `IEnumerable`-implementing Markdig
type), mirroring `MarkdigDocument`'s existing shape and rationale:

```powershell
class MarkdigElement {
  [Markdig.Syntax.MarkdownObject]$Element   # the raw Markdig block/inline (e.g. ListBlock, ListItemBlock)
  [MarkdigDocument]$Document                # owning document, for Pipeline/Context (rendering, re-parsing)

  MarkdigElement([Markdig.Syntax.MarkdownObject]$element, [MarkdigDocument]$document) {
    $this.Element  = $element
    $this.Document = $document
  }
}
```

`Select-Markdown*Block`/`ConvertTo-Markdown*Block` functions whose Markdig type is enumerable return a
`MarkdigElement` wrapping the real object, instead of the raw `ListBlock`/`ListItemBlock`/etc. directly.
`Add-*`/`Remove-*`/`Set-*`/`Update-*` functions that currently take the raw type as a parameter accept
`[MarkdigElement]` (or unwrap one passed via the pipeline the same way `MarkdigDocument` is already
unwrapped today), and use `.Element` internally wherever the raw Markdig object is needed (`.Count`,
`.IsOrdered`, `.Add(...)`, etc.).

**One generic class, not one per Markdig type** (rejected `MarkdigListBlock`, `MarkdigListItemBlock`, ...,
see Alternatives): keeps the wrapper itself free of per-Group boilerplate; a Group's own public functions
still provide type safety at the PowerShell layer by checking `.Element -is [Markdig.Syntax.ListBlock]` (or
whichever concrete type that Group owns) rather than relying on the wrapper's own declared type.

This is a design decision now fully implemented: `MarkdigElement`
(`source/PSMarkdig/classes/MarkdigElement.ps1`) superseded ADR-0014's comma-wrap/foreach-guard pattern for
enumerable Markdig types, and was retrofitted onto the already-merged `MarkdownListBlock` and
`MarkdownListItemBlock` Groups rather than left as dead code alongside the new wrapper.

## Consequences

- A `MarkdigElement`-wrapped value is immune to pipe/foreach/`@()` unrolling **by construction**, for any
  caller, anywhere - including the residual "piping a captured variable" hole ADR-0014 could not close. No
  per-function comma-wrap/foreach-guard comment is needed ever again for this class of hazard.
- `-Element`/`-List`/etc. parameters on affected functions change type from the raw Markdig type (e.g.
  `[Markdig.Syntax.ListBlock]`) to `[MarkdigElement]`, a breaking change to those functions' public
  signatures (acceptable pre-1.0 per `AGENTS.md`'s SemVer policy - `breaking -> MINOR` before `1.0.0`).
- Every future Group whose Markdig type is `ContainerBlock`/`ContainerInline`-derived
  (`MarkdownContainerBlock`, `MarkdownTable`, `MarkdownTableRow`, `MarkdownQuoteBlock`,
  `MarkdownFootnoteGroup`, `MarkdownDefinitionList`, ...) uses this wrapper from the start; no new per-type
  investigation needed.
- Non-enumerable Markdig types (`HeadingBlock`, `FencedCodeBlock`'s own scalar properties, etc.) are
  unaffected and keep returning/accepting the raw type directly - the wrapper is only introduced where the
  underlying type is itself enumerable.
- Retrofitting `MarkdownListBlock`/`MarkdownListItemBlock` was a non-trivial follow-up: every public
  function in both Groups (14 functions across 11 files) and their tests switched from the raw type to
  `MarkdigElement`; the scattered ADR-0014 comma-wrap comments/guards were already gone from those files by
  the time of the retrofit (ADR-0014 itself stays, since `Select-MarkdigDescendant` - the shared private
  helper - still comma-wraps its own emission for every caller, including Groups not yet retrofitted onto
  `MarkdigElement`).
- `ConvertTo-Markdown*Block` functions that detach a freshly-parsed element from its throwaway document (see
  `ConvertTo-MarkdownListBlock.ps1`, `ConvertTo-MarkdownListItemBlock.ps1`) set `MarkdigElement.Document` to
  `$null` for the detached element, since the throwaway document is discarded and has no real owner; callers
  that need a document (e.g. `Add-MarkdownListItemBlock`) pass the real one explicitly.

## Alternatives considered

- **Keep ADR-0014's comma-wrap/foreach-guard pattern, applied per Group.** Rejected: does not close the
  pipe-operator-on-a-captured-variable hole (fundamentally unfixable from the receiving side), and requires
  re-deriving + re-documenting the same workaround in every future Group with an enumerable type - already
  11 files across two Groups.
- **A dedicated wrapper class per Markdig type** (`MarkdigListBlock`, `MarkdigListItemBlock`,
  `MarkdigTableRow`, ...), mirroring Markdig's own type hierarchy. Keeps strong PowerShell parameter typing
  (`[MarkdigListBlock]$List` instead of `[MarkdigElement]$List` + a runtime `.Element -is [...]` check), but
  means a new, nearly-identical class for every future Group - rejected in favor of the single generic
  wrapper, consistent with `MarkdigDocument`'s own "deliberately minimal" precedent
  ([ADR-0003](0003-minimal-markdigdocument.md)).
- **`Write-Output -NoEnumerate` at every emission site.** Already rejected in
  [ADR-0014](0014-comma-wrap-enumerable-single-matches.md) for wrapping non-enumerable scalars too, breaking
  ~40 existing direct-assignment callers; a wrapper class avoids this entirely by making the *value itself*
  non-enumerable, not by changing how it's emitted.

## Notes

Raised by the user directly ("That enrolling is exactly why we made a wrapper object for
Markdig.MarkdownDocument") immediately after `MarkdownListItemBlock` (PR #45) merged, in response to the
comma-wrap workaround's residual pipe-operator hole surfacing as a real test failure during that Group's own
rebase. See `docs/ROADMAP.md` "Design and refactoring - still open" for the tracked follow-up Topic.

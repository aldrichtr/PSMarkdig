# 0014. Comma-wrap (`,$item`) enumerable single matches before re-emitting from a pipeline function

- Status: Accepted
- Date: 2026-12-09
- Deciders: aldrichtr (via agent session)

## Context

`Select-MarkdigDescendant` (`source/PSMarkdig/private/Element/Select-MarkdigDescendant.ps1`) walks the AST
and returns descendant elements via Markdig's generic `Descendants<T>()` extension method, invoked through
reflection. For most Markdig types a single match is a scalar object and causes no surprises. But
`Markdig.Syntax.ListBlock` (and `ListItemBlock`, also a `ContainerBlock`) implements `IList<Block>`, i.e. it
is itself `IEnumerable`.

The `Type`-filter branch originally returned the bare result of `method.Invoke(...)` - an
`IEnumerable<ListBlock>` - directly from the function body (inside a `foreach`, bare `$item`, or similar).
When that `IEnumerable<ListBlock>` contains exactly one `ListBlock`, PowerShell's own pipeline-output
machinery enumerates it once to get that `ListBlock`, then - because a `ListBlock` is itself enumerable -
enumerates it a *second* time, scattering its `ListItemBlock` children onto the pipeline instead of emitting
the single `ListBlock`. A caller expecting one list block (to inspect `IsOrdered`, splice it into another
document via `$doc.Ast.Add($list)`, etc.) silently receives its list items instead, and `$doc.Ast.Add(...)`
then throws `MethodException: Cannot find an overload for "Add" and the argument count` because it was
handed an array of `ListItemBlock`, not a `ListBlock`.

This is not unique to the pipe operator. PowerShell re-enumerates any `IEnumerable` value wherever that
value crosses an "unroll point" - the output stream of a function/script block, and consumer-side constructs
like `@(...)` or `foreach` that are handed that already-scalar `IEnumerable` value. A `ListBlock` captured
correctly as a scalar (`$x -is [Markdig.Syntax.ListBlock]` is `true`) will *still* unroll into its own
`ListItemBlock` children if a caller then wraps it in `@($x)` or iterates it with `foreach ($i in $x)`

- because that is simply what `@()`/`foreach` do to any `IEnumerable`, scalar-ListBlock or not. The bug this
  ADR addresses is specifically the *first* unroll, at the point a helper function re-emits its own result;
  once a `ListBlock` is correctly held as a scalar, callers must not themselves wrap it in `@()` before
  checking its type (the regression test in `tests/PSMarkdig/Element/Select-MarkdigDescendant.Tests.ps1`
  demonstrates the right way to assert this).

## Decision

Wrap each matched item with the **unary comma operator** (`,$item`) at the exact point it is re-emitted from
a `foreach` inside the function, rather than returning the bare `IEnumerable<T>` or a bare loop variable:

```powershell
$items = $method.Invoke($objExtensions, @(, $mdObject))
foreach ($item in $items) {
  ,$item
}
```

`,$item` forces PowerShell to treat the single value as one pipeline object rather than unrolling it, for
both pipe (`|`) and direct-assignment (`$x = Fn`) consumption styles, without changing behavior for
non-enumerable matches (e.g. `HeadingBlock`) or for the multi-match case (2+ items still emit as 2+ separate
objects).

This fix is scoped to `Select-MarkdigDescendant`'s `Type`-filter branch. Any future `Select-*` function that
itself captures an already-enumerable Markdig value into a variable and needs to re-emit it (rather than
simply calling `Select-MarkdigDescendant` and letting its output flow straight through) must apply the same
comma-wrap at its own output point - each function boundary where a value is captured and then
bare-re-emitted is a fresh opportunity for the same unroll, not something fixed permanently by patching one
shared helper. In practice, most `Select-Markdown*Block` wrappers (e.g. `Select-MarkdownHeadingBlock`) call
`Select-MarkdigDescendant` and let its result flow straight back out without capturing it into an
intermediate variable first, so they inherit the fix automatically and need no changes of their own.

### Rejected: `Write-Output -NoEnumerate`

`Write-Output -NoEnumerate $item` also prevents the unroll, but it does so by wrapping *every* value -
including ordinary non-enumerable scalars - so that direct-assignment callers receive a
`System.Collections.Generic.List[object]` wrapper even for a single non-enumerable result. This broke ~40
existing tests when tried (`YamlFrontMatterBlock`, `Get-MarkdigAttribute`, `ConvertTo-MarkdigObject`),
because those call sites expect a bare scalar back, not a wrapped single-item list. The comma operator only
affects the one value it's applied to and preserves the existing scalar-in/scalar-out contract for
non-enumerable types.

## Consequences

- `Select-MarkdigDescendant -Type 'ListBlock'` now correctly returns a scalar `ListBlock` for a single-list
  document (not its unrolled `ListItemBlock` children), and an array of `ListBlock` for a multi-list
  document - verified by both direct assignment and pipeline-bound consumption in
  `tests/PSMarkdig/Element/Select-MarkdigDescendant.Tests.ps1`.
- This was a hard prerequisite for the `MarkdownListBlock` Group (`Select-`/`Add-`/etc.
  `-MarkdownListBlock`): `$doc.Ast.Add(...)` requires a true `Markdig.Syntax.ListBlock`, not an unrolled
  array of `ListItemBlock`.
- Test authors asserting a scalar-or-array result from a type whose single-match form is itself enumerable
  must not wrap the raw result in `@()` before checking its shape - `@($result)` always enumerates an
  `IEnumerable`, including a correctly-returned scalar `ListBlock`. Check
  `$result -is [Markdig.Syntax.ListBlock]` (or the relevant type) directly first.
- A related, *consumer-side* pitfall for any enumerable Markdig type: PowerShell's pipe operator (`|`)
  always enumerates its left-hand value when that value is itself `IEnumerable`, regardless of how correctly
  it was produced. A scalar `ListBlock` held in a variable unrolls into its `ListItemBlock` children the
  moment it is piped on its own (`$list | Remove-MarkdownListBlock`), causing a parameter-binding failure
  (`Remove-MarkdownListBlock.ps1`'s `.NOTES` documents this). This is standard PowerShell pipe semantics
  acting on the *caller's* stored variable, not a bug introduced anywhere in this module, and it cannot be
  fixed on the receiving function's side. Unbroken pipeline chains
  (`$doc | Select-MarkdownListBlock | Remove-MarkdownListBlock`, where the value flows straight through
  without being captured into a variable first) and direct argument passing
  (`Remove-MarkdownListBlock -List $list`) are both unaffected and are the two supported calling conventions
  for any `Select-Markdown*Block`/`*-Markdown*Block` pair where the selected type is itself enumerable.

## Alternatives considered

- `Write-Output -NoEnumerate` - rejected, see above.
- An explicit `if ($items -is [TheType]) { ,$items } else { foreach (...) { ,$_ } }` scalar/array
  disambiguation guard at every call site - rejected as unnecessary extra complexity once it was confirmed
  (via reflection-level tracing) that `Select-MarkdigDescendant`'s own comma-wrapped `foreach` already
  produces the correct scalar-or-array shape for its caller; no downstream guard is needed unless a caller
  itself re-captures and re-emits the value through another bare assignment.
- Coercing the reflection result through `[object[]]` or `.ToArray()` before the `foreach` - rejected,
  doesn't change the final emission step where the actual unroll happens.

## Notes

Investigated as part of the `MarkdownListBlock` Group implementation (`feat/markdown-list-block`). Several
rounds of ad-hoc verification scripts run via `pwsh -File` gave misleading *negative* results because those
scripts picked up PowerShell's bundled `Markdig.Signed 0.44.0` assembly for bare
`[Markdig.Syntax.ListBlock]` type-literal checks (evaluated before the module's own pinned `Markdig 1.6.0`
assembly was in scope), making `-is [Markdig.Syntax.ListBlock]` checks against the real (`Markdig 1.6.0`)
type always report `False` in that harness. The real module/Pester test context (which loads
`RequiredAssemblies` correctly) does not have this problem; see
[ADR-0002](0002-pin-single-markdig-load-once.md) for the two-assembly coexistence this project relies on.

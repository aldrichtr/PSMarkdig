---
title: Style guide
---

## Style guide

Catalog of PowerShell **idioms** used in PSMarkdig: recurring, named code shapes that are narrower than a
convention (a rule, like "approved verbs only" in `AGENTS.md`) and smaller than an architecture decision (an
ADR, like "wrap Markdig's AST"). An idiom is "the way we write this particular small thing" - worth naming
so it's recognizable on sight and reused consistently, instead of reinvented per-function.

This complements [AGENTS.md](../../AGENTS.md) (naming, verb semantics, branching) and `docs/adr/` (durable
design decisions). Idioms here are style, not contract: changing one doesn't break callers.

### Entry format

Each idiom is a subsection with:

- **When to use it** - the trigger condition.
- **Example** - the idiom itself, as it should appear in PSMarkdig source.
- **Rationale** - why this shape over the obvious alternative.
- *(optional)* **Don't** - the shape it replaces, when the contrast is useful.

## Idioms

### Array-join string assembly

**When to use it:** Building a string that would otherwise be a single long interpolated line mixing literal
text, variables, and non-text tokens like `$PSStyle` escape codes.

**Example:**

```powershell
$foo = (@(
    'This is a plain string',
    "the value of bar is $bar",
    $PSStyle.Foreground.Yellow,
    'This part should be yellow',
    $PSStyle.Reset
  ) -join ' ')
```

**Rationale:** Each piece - literal, interpolated, style code - is its own array element on its own line, so
the string's structure reads top-to-bottom instead of being buried in one long line. It also sidesteps
`MD013`/line-length concerns and keeps diffs to one line per changed piece instead of rewriting the whole
string.

**Don't:**

```powershell
$foo = "This is a plain string the value of bar is $bar $($PSStyle.Foreground.Yellow)This part should be yellow$($PSStyle.Reset)"
```

### Begin/End debug banner

**When to use it:** Any public (and most private) function, to mark entry/exit in `-Debug` output.

**Example:**

```powershell
begin {
  Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
}
...
end {
  Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
}
```

**Variation:**

```powershell
begin {
  $self = $MyInvocation.MyCommand
  Write-Debug "`n$('-' * 80)`n-- Begin $($self.Name)`n$('-' * 80)"
}
...
end {
  Write-Debug "`n$('-' * 80)`n-- End $($self.Name)`n$('-' * 80)"
}
```

Prefer `$self` when the function needs `$MyInvocation.MyCommand` more than once (e.g. recursion, or reuse
after `begin` for a help/usage message), so it's resolved once instead of repeated.

**Rationale:** `$MyInvocation.MyCommand.Name` means the banner is correct even after a rename or copy-paste
into a new function. The rule divider makes nested/pipelined calls visually separable when
`-Debug`/`-Verbose` output from several functions interleaves on the console.

### Terminating error wrapper

**When to use it:** Wrapping any call in `process`/`begin` that can throw, where the function should fail as
the caller (preserving `$PSCmdlet`'s error, not a generic one) instead of continuing.

**Example:**

```powershell
try {
  $fmblock = $Document | Select-MarkdownYamlFrontMatterBlock
} catch {
  $PSCmdlet.ThrowTerminatingError($PSItem)
}
```

For a function-raised error (not caught from elsewhere), construct an `[ErrorRecord]` and throw it the same
way:

```powershell
if ($null -eq $fmblock) {
  $PSCmdlet.ThrowTerminatingError(
    [ErrorRecord]::new(
      [System.Exception]::new('Frontmatter not found in document'),
      'MarkdownYamlFrontMatterBlockNotFound',
      [ErrorCategory]::ObjectNotFound,
      $Document
    ))
}
```

> **Note:** `ErrorRecord` and `ErrorCategory` are in the `System.Management.Automation` namespace, and need
> a `using namespace` statement in the source file to resolve unqualified.

**See also:** Using namespaces in source files

**Rationale:** `$PSCmdlet.ThrowTerminatingError($PSItem)` re-throws with the **advanced function's** call
context (correct `InvocationInfo`, respects `-ErrorAction`), unlike a bare `throw` or `Write-Error`, which
either loses cmdlet context or doesn't stop the pipeline. Constructing an explicit `[ErrorRecord]` for
function-raised errors gives callers a stable `.CategoryInfo`/`.FullyQualifiedErrorId`
(`MarkdownYamlFrontMatterBlockNotFound` above) to catch on, instead of matching error message text.

### `ShouldProcess` mutation guard

**When to use it:** Any function with `SupportsShouldProcess` that mutates the AST or an in-memory object
(`Add-*`, `Remove-*`, `Set-*`, `Update-*`). The guard wraps **only** the mutation, not surrounding
validation/lookup.

**Example:**

```powershell
$description = "H$($Heading.Level) '$inlineText' at line $($Heading.Line)"

if ($PSCmdlet.ShouldProcess($description, 'Remove heading')) {
  Write-Debug "Removing heading: $description"
  # Markdig's Block.Remove() handles parent/child cleanup
  $Heading.Remove()
}
```

**Rationale:** Validation (does the target exist? is the input well-formed?) should run - and throw - even
under `-WhatIf`, so callers see real errors during a dry run; only the actual mutation is skipped. Building
`$description` from the target's own data (not a static string) makes `-WhatIf`/`-Confirm` output specific
enough to be useful, e.g.
`What if: Performing the operation "Remove heading" on target "H3 'Old Section' at line 12".`

### Using namespaces in source files

**Rationale:** Shortening the typename is more legable than long, fully-qualified class names. Putting the
using statement everywhere that the type is used ensures that there are no types defined in the source that
does not resolve.

**When to use it:** Any function, class, or enum that uses a dotnet type. Every instance where the type is
used should have the `using namespace` in it; **ModuleBuilder**'s `Build-Module` consolidates and
de-duplicates `using` statements internally when merging source files into the built module, so repeating
one per file is safe and doesn't produce duplicate statements in the built `.psm1`.

**Example:**

```powershell
# source/Foo/public/ConvertTo-Foo.ps1
using namespace System.Collections

function ConvertTo-Foo {
  #...
  $collect = [ArrayList]::new()
}
```

### Return All or Some in `Get-*` commands

**Rationale:** A PowerShell idiom for the `Get` verb is to return all items in a collection when no
parameter is given, even though the noun is singular by convention, e.g. `Get-ChildItem`. If a parameter is
given, then the output is reduced to only the items matching.

**When to use it:** Whenever a `Get` command has a property that may limit the output

**Example:** Instead of collecting all the items in an internal array first, or doing more than one
conditional on the item, fold the case where no parameter is given and the match into the same loop.

```powershell
foreach ($item in $collection) {
  if ((-not ($PSBoundParameters.ContainsKey('Name'))) -or
      ($item.Name -like $Name)) {
        [PSCustomObject]@{
          #...
        }
      } | Write-Output
}
```

```powershell
# or if we want to have an implicit wildcard

foreach ($item in $collection) {
  if ((-not ($PSBoundParameters.ContainsKey('Name'))) -or
      ($item.Name -like "*$Name*")) { # <--- note the asterisks
        [PSCustomObject]@{
          #...
        }
      } | Write-Output
}
```

**See also:** `source/PSMarkdig/private/Element/Get-MarkdigType.ps1` - real usage of the first form (`-Name`
optional, exact match folded into the pipeline instead of a separate `if`/`else`).

### Return objects or hashtables

**Rationale:** When a function normally returns objects, offer a means of returning a hashtable as well

**When to use:** When additional manipulation of data is required, because adding, removing, and rearranging
fields and values is easier with a hashtable.

**Example:**

```powershell
function Get-Foo {
  #...
  # Optionally return a hashtable instead of an object
  [Parameter(
  )]
  [switch]$AsHashtable
  #...

  # Build the output as a hashtable first
  $fooItem = @{
    Name = $name
    Age  = $age
    # ...
  }

  # Defer convertion to an object until the time we write it to the pipeline
  if ($AsHashtable) {
    $fooItem
  } else {
    $fooItem['PSTypeName'] = 'PSFooinator.FooInfo'
    [PSCustomObject]$fooItem
  }
}
```

**See also:** `source/PSMarkdig/public/Element/YamlFrontMatter/ConvertFrom-MarkdownYamlFrontMatterBlock.ps1`
adds a third branch, `-Ordered`, that returns the hashtable's own ordered-dictionary form unconverted (no
`PSTypeName`/`[PSCustomObject]` cast); `-AsHashtable` and `-Ordered` are independent switches, not mutually
exclusive by parameter set.

### `MarkdigElement` unwrap/rewrap

**When to use it:** Any public function for a Markdig type that is itself `IEnumerable`
(`ContainerBlock`/`ContainerInline`-derived - `ListBlock`, `ListItemBlock`, and future types like
`Table`/`QuoteBlock`). Such types get unrolled by PowerShell's pipe operator the instant a scalar instance
is piped, even from a captured variable (`$list | Remove-MarkdownListBlock`); see
[ADR-0015](../adr/0015-markdigelement-wrapper-for-enumerable-elements.md). `Select-*`/`ConvertTo-*` return a
`[MarkdigElement]`; `Add-*`/`Remove-*`/`Set-*`/`Update-*` accept one instead of the raw Markdig type.

**Example:**

```powershell
param(
  [Parameter(Mandatory, ValueFromPipeline)]
  [MarkdigElement]$ListItem
)
process {
  $rawItem = $ListItem.Element

  # ... read/mutate $rawItem, e.g. $rawItem.Remove() ...

  if ($PassThru) {
    [MarkdigElement]::new($rawItem, $ListItem.Document)
  }
}
```

**Rationale:** `.Element` holds the real Markdig object; `.Document` carries the owning `MarkdigDocument`
along for functions that need to re-render or re-parse. Re-wrapping a `-PassThru`/return value with
`[MarkdigElement]::new(...)` (rather than returning `$rawItem` directly) keeps it immune to pipe unrolling
for whatever the caller does with it next. A `ConvertTo-*` function that detaches the element from a
throwaway document sets `Document` to `$null` on the new wrapper, since there's no real owner to carry.

**Don't:**

```powershell
# Local variable name differs from the parameter only by case - PowerShell variable names are
# case-insensitive, so this *reassigns the parameter itself* with the raw object, not a new local.
# Any later code (or a -PassThru using $ListItem.Document) now sees a raw Markdig object where a
# [MarkdigElement] was expected, throwing a cast exception the next time it's used as one.
process {
  $listItem = $ListItem.Element   # <- $listItem and $ListItem are the SAME variable
  $listItem.Remove()
}
```

Always give the unwrapped local a name that differs from the parameter by more than case (`$rawItem`,
`$rawList`, ...), never just a different capitalization of the same word.

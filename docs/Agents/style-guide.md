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

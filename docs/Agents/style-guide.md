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

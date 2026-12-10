
using namespace Markdig.Syntax

class MarkdigElement {
  <#
  .SYNOPSIS
    Generic wrapper for an enumerable Markdig block/inline that prevents pipeline unrolling.
  .DESCRIPTION
    Markdig.Syntax.ContainerBlock and Markdig.Syntax.Inlines.ContainerInline (and anything
    derived from them, e.g. ListBlock, ListItemBlock) implement IEnumerable, which causes
    PowerShell to unroll them at every "unroll point" - a function's output stream, the pipe
    operator, @(...), foreach - including when a caller holds one in a variable and pipes it
    (`$list | Some-Function`), which unrolls at the pipe operator itself before the receiving
    function ever runs. This one generic class wraps any such element so it can be piped and
    assigned like any other object, the same way MarkdigDocument already does for
    MarkdownDocument (see ADR-0003, ADR-0015).

    One generic class is used for every enumerable Markdig type rather than a dedicated class
    per type (e.g. no separate MarkdigListBlock/MarkdigListItemBlock) - see ADR-0015's
    Alternatives. Type safety for a specific Group's functions is enforced in the function body
    (e.g. `$Element.Element -is [ListBlock]`), not by the wrapper's own declared type.
  .PARAMETER Element
    The raw Markdig block/inline being wrapped (e.g. a ListBlock or ListItemBlock)
  .PARAMETER Document
    The MarkdigDocument this element came from (for Pipeline/Context access - rendering,
    re-parsing). $null for a detached element with no real owning document (e.g. the output
    of a ConvertTo-Markdown*Block that re-parsed a throwaway document and then detached the
    result - see ADR-0015's Consequences).
  #>

  [MarkdownObject]$Element
  [MarkdigDocument]$Document

  MarkdigElement([MarkdownObject]$element, [MarkdigDocument]$document) {
    $this.Element  = $element
    $this.Document = $document
  }

  [string] ToString() {
    return "MarkdigElement [$($this.Element.GetType().Name)]"
  }
}


using namespace Markdig.Renderers
using namespace Markdig.Renderers.Roundtrip
using namespace Markdig.Syntax.Inlines
using namespace Markdig.Extensions.SmartyPants

class MarkdigSmartyPantRoundtripRenderer : RoundtripObjectRenderer[SmartyPant] {
  <#
  .SYNOPSIS
    Roundtrip renderer for Markdig.Extensions.SmartyPants.SmartyPant.
  .DESCRIPTION
    Markdig's SmartyPants extension (enabled by default in New-MarkdigPipeline.ps1's opinionated
    "all extensions on" list) replaces typographic sequences - `--`, `---`, `...`, `'`, `"`, `<<`,
    `>>` - with a SmartyPant inline that only knows how to render itself as HTML entities
    (Markdig.Extensions.SmartyPants.HtmlSmartyPantRenderer). RoundtripRenderer's constructor (see
    Markdig.Renderers.Roundtrip.RoundtripRenderer) registers no renderer for SmartyPant at all, so
    without this class a parsed SmartyPant falls through RendererBase.Write's fallback for a
    LeafInline with no children: nothing is written and the original characters simply vanish
    (confirmed: "A -- B" round-trips to "A  B", "Wait..." to "Wait", a table's
    "| --- | --- |" header separator to "|  |  |"). Markdig's own Roundtrip.md documents this as a
    known, unaddressed gap ("Extensions are currently not supported" for roundtrip), consistent
    with the project's GFM roundtrip tracking issue (xoofx/markdig#155) still listing SmartyPants
    as unchecked - this renderer closes that gap for PSMarkdig specifically, the same way
    MarkdigTableRoundtripRenderer closes it for Table.

    Unlike the emoji/smiley case (see New-MarkdigPipeline.ps1's $wanted list), this is fixed by
    writing a renderer rather than disabling the extension: SmartyPant.Type (a SmartyPantType enum)
    plus .OpeningCharacter carry enough information to reconstruct the exact original source text
    losslessly - there is no plain-ASCII-vs-glyph ambiguity to resolve, just a missing renderer.
  .NOTES
    SmartyPant.ToString() (see Markdig.Extensions.SmartyPants.SmartyPant) is NOT used here - it
    exists for a different purpose (HtmlSmartyPantRenderer's HTML-entity fallback text) and is
    lossy for exactly the two-vs-three-character cases this renderer most needs to distinguish:
    it returns the same "--" for both Dash2 (`--`) and Dash3 (`---`), and "." for Ellipsis (`...`,
    an actual 3-character sequence), which would silently drop a `-` or two `.`s on every
    round-trip. Confirmed by direct inspection of parsed SmartyPant.Type/OpeningCharacter against
    source text for every SmartyPantType value (dash2, dash3, ellipsis, left/right quote,
    left/right double quote - both the `"` and the `''` spelling, left/right angle quote).
  #>
  [void] Write([RoundtripRenderer]$renderer, [SmartyPant]$obj) {
    $text = switch ($obj.Type) {
      ([SmartyPantType]::Quote) { "$($obj.OpeningCharacter)" }
      ([SmartyPantType]::LeftQuote) { "'" }
      ([SmartyPantType]::RightQuote) { "'" }
      ([SmartyPantType]::DoubleQuote) { "$($obj.OpeningCharacter)" }
      ([SmartyPantType]::LeftDoubleQuote) { if ($obj.OpeningCharacter -eq "'") { "''" } else { '"' } }
      ([SmartyPantType]::RightDoubleQuote) { if ($obj.OpeningCharacter -eq "'") { "''" } else { '"' } }
      ([SmartyPantType]::LeftAngleQuote) { '<<' }
      ([SmartyPantType]::RightAngleQuote) { '>>' }
      ([SmartyPantType]::Ellipsis) { '...' }
      ([SmartyPantType]::Dash2) { '--' }
      ([SmartyPantType]::Dash3) { '---' }
      default { "$($obj.OpeningCharacter)" }
    }
    $renderer.Write($text)
  }
}

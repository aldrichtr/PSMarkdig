
using namespace Markdig.Helpers
using namespace Markdig.Syntax

function Get-MarkdownLineEnding {
  <#
  .SYNOPSIS
    Return the detected line ending for a Markdig document/element.
  .DESCRIPTION
    Markdig already tracks line endings (`[Markdig.Helpers.NewLine]`, per-block `Block.NewLine`,
    populated when the pipeline has `TrackTrivia`). This replaces PSMarkdig's old `LineEnding`
    property on `MarkdigDocument`. Accepts a `[MarkdigDocument]` wrapper or raw `[MarkdownObject]`.
    Scans descendants for the first block with a non-None `NewLine`; falls back to `-Default`
    (`LineFeed`). Returns `[Markdig.Helpers.NewLine]`.
  .PARAMETER Default
    Fallback `NewLine` when nothing is detected. Default `LineFeed`.
  #>
  [CmdletBinding()]
  [OutputType([NewLine])]
  param(
    [Parameter(Mandatory, ValueFromPipeline, Position = 0)]
    [object]$Element,

    [Parameter()]
    [NewLine]$Default = [NewLine]::LineFeed
  )
  process {
    # scan self + descendants for first real newline.
    # NOTE: Markdig.Syntax.MarkdownDocument implements IEnumerable; wrap to prevent PowerShell unrolling
    # into Object[] (and let Select-MarkdigDescendant handle MarkdigDocument unwrapping).
    foreach ($b in @(Select-MarkdigDescendant -Element $Element)) {
      if ($b.NewLine -ne [NewLine]::None) { return $b.NewLine }
    }
    # element itself (block) if not returned by Descendants
    $self = if ($Element -is [MarkdigDocument]) { $Element.Ast } else { $Element }
    if ($self -is [Block] -and $self.NewLine -ne [NewLine]::None) { return $self.NewLine }
    return $Default
  }
}


using namespace System.IO
using namespace Markdig

function New-MarkdigPipelineBuilder {
  <#
  .SYNOPSIS
    Create a new pipeline builder
  #>
  [CmdletBinding()]
  param(
    # Use precise source location (slower but more accurate parsing)
    [Parameter()]
    [switch]$PreciseSourceLocation,


    # Parse and track trivia such as whitespace, extra heading characters, and unescaped string values
    [Parameter()]
    [switch]$TrackTrivia
  )

  $builder = [MarkdownPipelineBuilder]::new()
  if ($TrackTrivia) {
    # EnableTrackTrivia() both sets TrackTrivia and swaps the FencedCodeBlockParser's
    # InfoParser to RoundtripInfoParser, which is required for fenced code block info
    # strings and trivia to roundtrip correctly.
    $null = [MarkdownExtensions]::EnableTrackTrivia($builder)
  }
  $builder.PreciseSourceLocation = [bool]$PreciseSourceLocation

  return $builder
}
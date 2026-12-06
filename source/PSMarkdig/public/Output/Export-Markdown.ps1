
using namespace System
using namespace System.IO
using namespace System.Text

function Export-Markdown {
  <#
  .SYNOPSIS
    Write a [MarkdigDocument] back to a Markdown file (write-back / round trip).
  .DESCRIPTION
    Renders the document to Markdown (Markdig roundtrip renderer, `Write-MarkdownElement`)
    and writes it to `-Path`, or to `$Document.Path` when `-Path` is omitted.
    Uses the original source `[System.Text.Encoding]` (`$Document.Encoding`, incl. BOM) unless
    `-Encoding` is given. Line endings are those tracked by Markdig (`NewLine`/trivia); no
    re-normalization. Use `-WhatIf`, `-Confirm`, `-PassThru`. Returns nothing (or `-PassThru`).
    Pipeline output is `Write-MarkdownElement`; `Export-*` writes to a file.
  #>
  [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Low')]
  param(
    # The MarkdigDocument to write
    [Parameter(Mandatory, ValueFromPipeline, Position = 0)]
    [MarkdigDocument]$Document,

    # Output file. Defaults to $Document.Path. Required if $Document.Path is $null.
    [Parameter(Position = 1)]
    [Alias('FilePath', 'OutFile')]
    [string]$Path,

    # Encoding. Defaults to $Document.Encoding, else UTF-8 (no BOM).
    [Parameter()]
    [System.Text.Encoding]$Encoding,

    # Include link reference definitions at the end (see Write-MarkdownElement -RenderLinkReferences)
    [Parameter()]
    [switch]$RenderLinkReferences,

    # Pass through the written path
    [Parameter()]
    [switch]$PassThru
  )
  process {
    $target = if ($PSBoundParameters.ContainsKey('Path') -and $Path) { $Path }
              elseif ($Document.Path) { $Document.Path }
              else { throw "No -Path given and `$Document.Path is null. Specify -Path." }

    $enc = if ($PSBoundParameters.ContainsKey('Encoding') -and $Encoding) { $Encoding }
           elseif ($Document.Encoding) { $Document.Encoding }
           else { [System.Text.Encoding]::UTF8 }

    $markdown = Write-MarkdownElement -Element $Document -RenderLinkReferences:$RenderLinkReferences

    if ($PSCmdlet.ShouldProcess($target, 'Export markdown')) {
      $full = if ([IO.Path]::IsPathRooted($target)) { $target } else { [IO.Path]::GetFullPath((Join-Path (Get-Location) $target)) }
      $dir = [IO.Path]::GetDirectoryName($full)
      if ($dir -and -not (Test-Path $dir)) { $null = New-Item -ItemType Directory -Path $dir -Force }
      [IO.File]::WriteAllText($full, $markdown, $enc)
      if ($PassThru) { $full }
    }
  }
}


using namespace Markdig.Extensions.Yaml

function ConvertTo-MarkdownYamlFrontMatterBlock {
  <#
  .SYNOPSIS
    Convert a PowerShell object into a YAML front matter block
  .DESCRIPTION
    Serializes the given object (hashtable or PSObject) to YAML and parses it back into a
    detached Markdig.Extensions.Yaml.YamlFrontMatterBlock. The returned block is not attached
    to any document - use Add-MarkdownYamlFrontMatterBlock to insert it into one, or splice it
    into an AST directly.
  .EXAMPLE
    PS> $block = @{ title = 'New Document' } | ConvertTo-MarkdownYamlFrontMatterBlock
  #>
  [CmdletBinding()]
  [OutputType([Markdig.Extensions.Yaml.YamlFrontMatterBlock])]
  param(
    # The object to convert into front matter (hashtable or PSObject)
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [object]$InputObject,

    # An existing MarkdigDocument to use for the pipeline, context, and line ending.
    # When omitted, a default pipeline and LF line ending are used.
    [Parameter()]
    [MarkdigDocument]$Document
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
    # TODO: Offer these as configuration options
    # Number of nested object levels before parser truncates output
    $conversion_depth = 16
    $indentLists = $true
    $scalar_style = 'SingleQuoted'
    $collection_style = 'Block'
  }
  process {
    $formatOptions = @{
      ScalarStyle     = $scalar_style
      CollectionStyle = $collection_style
      PassThru        = $true
    }
    $convertOptions = @{
      Depth          = $conversion_depth
      IndentSequence = $indentLists
    }

    try {
      $nl = if ($Document) {
        switch ((Get-MarkdownLineEnding $Document)) {
          ([Markdig.Helpers.NewLine]::CarriageReturnLineFeed) { "`r`n" }
          ([Markdig.Helpers.NewLine]::CarriageReturn)         { "`r" }
          default                                             { "`n" }
        }
      } else {
        "`n"
      }
      $newDocSource = (@(
          '---',
          ($InputObject | Add-YamlFormat @formatOptions | ConvertTo-Yaml @convertOptions),
          '---'
        ) -join $nl)
      Remove-Variable @('formatOptions', 'convertOptions') -Force
    } catch {
      $PSCmdlet.ThrowTerminatingError($PSItem)
    }

    try {
      $options = @{ Content = $newDocSource }
      if ($Document) {
        $options['Pipeline'] = $Document.Pipeline
        $options['Context'] = $Document.Context
      }
      $newDoc = ConvertTo-MarkdigObject @options
      Remove-Variable 'options'
    } catch {
      $PSCmdlet.ThrowTerminatingError($PSItem)
    }

    if ($null -ne $newDoc) {
      try {
        $newFm = $newDoc | Select-MarkdownYamlFrontMatterBlock
      } catch {
        $PSCmdlet.ThrowTerminatingError($PSItem)
      }

      if ($null -ne $newFm) {
        $null = $newDoc.Ast.Remove($newFm)
        $newFm
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

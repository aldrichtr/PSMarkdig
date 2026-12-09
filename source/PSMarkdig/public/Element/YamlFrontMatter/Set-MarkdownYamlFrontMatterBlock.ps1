
function Set-MarkdownYamlFrontMatterBlock {
  <#
  .SYNOPSIS
    Replace the YAML Frontmatter with the given object
  .DESCRIPTION
    Overwrites the document's existing YAML front matter block wholesale with the
    values in -Frontmatter. The document must already have a front matter block;
    use Add-MarkdownYamlFrontMatterBlock to insert one where none exists.
  #>
  [CmdletBinding(
    SupportsShouldProcess
  )]
  param(
    # A hashtable of values to update the yaml frontmatter with
    [Parameter(
      Position = 0
    )]
    [hashtable]$Frontmatter,

    # The MarkdigDocument to update
    [Parameter(
      Mandatory,
      ValueFromPipeline
    )]
    [MarkdigDocument]$Document
  )
  begin {
    # TODO: Offer these as configuration options
    # Number of nested object levels before parser truncates output
    $conversion_depth = 16
    $indentLists = $true
    $scalar_style = 'SingleQuoted'
    $collection_style = 'Block'
  }
  process {
    try {
      $fmblock = $Document | Select-MarkdownYamlFrontMatterBlock
    } catch {
      $PSCmdlet.ThrowTerminatingError($PSItem)
    }

    if ($null -eq $fmblock) {
      $PSCmdlet.ThrowTerminatingError(
        [ErrorRecord]::new(
          [System.Exception]::new('Frontmatter not found in document'),
          'MarkdownYamlFrontMatterBlockNotFound',
          [ErrorCategory]::ObjectNotFound,
          $Document
        ))
    }

    # removal happens inside ShouldProcess (not separately, so -WhatIf is honored)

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
      $nl = switch ((Get-MarkdownLineEnding $Document)) {
        ([Markdig.Helpers.NewLine]::CarriageReturnLineFeed) { "`r`n" }
        ([Markdig.Helpers.NewLine]::CarriageReturn)         { "`r" }
        default                                             { "`n" }
      }
      $newDocSource = (@(
          '---',
          ($Frontmatter | Add-YamlFormat @formatOptions | ConvertTo-Yaml @convertOptions),
          '---'
        ) -join $nl)
      Remove-Variable @('formatOptions', 'convertOptions') -Force
    } catch {
      $PSCmdlet.ThrowTerminatingError($PSItem)
    }

    try {
      $options = @{
        Content  = $newDocSource
        Pipeline = $Document.Pipeline
        Context  = $Document.Context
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
        try {
          if ($PSCmdlet.ShouldProcess('Frontmatter', 'Set')) {
            $null = $newDoc.Ast.Remove($newFM)
            $null = $Document.Ast.Remove($fmblock)
            $null = $Document.Ast.Insert(0, $newFm)
          }
        } catch {
          $PSCmdlet.ThrowTerminatingError($PSItem)
        }
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}


using namespace System.Management.Automation

function Add-MarkdownYamlFrontMatterBlock {
  <#
  .SYNOPSIS
    Insert a new YAML front matter block into a document that doesn't have one
  .DESCRIPTION
    Builds a YAML front matter block from the given hashtable and inserts it at the
    start of the document. Throws if the document already has front matter - use
    Set-MarkdownYamlFrontMatterBlock to overwrite or Update-MarkdownYamlFrontMatterBlock
    to merge into existing front matter.
  .EXAMPLE
    PS> $doc | Add-MarkdownYamlFrontMatterBlock @{ title = 'New Document' }
  #>
  [CmdletBinding(
    SupportsShouldProcess
  )]
  param(
    # A hashtable of values to create the yaml frontmatter from
    [Parameter(
      Position = 0
    )]
    [hashtable]$Frontmatter,

    # The MarkdigDocument to add front matter to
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

    if ($null -ne $fmblock) {
      $PSCmdlet.ThrowTerminatingError(
        [ErrorRecord]::new(
          [System.Exception]::new('Document already has front matter; use Set-MarkdownYamlFrontMatterBlock or Update-MarkdownYamlFrontMatterBlock'),
          'MarkdownYamlFrontMatterBlockAlreadyExists',
          [ErrorCategory]::InvalidOperation,
          $Document
        ))
    }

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
          if ($PSCmdlet.ShouldProcess('Frontmatter', 'Add')) {
            $null = $newDoc.Ast.Remove($newFm)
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

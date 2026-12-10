
using namespace System.Management.Automation
using namespace Markdig.Syntax

function Select-MarkdownListBlock {
  <#
  .SYNOPSIS
    Return the list block(s) in a parsed markdown document.
  .DESCRIPTION
    Accepts a [MarkdigDocument] wrapper or raw [MarkdownDocument] and returns the raw
    Markdig.Syntax.ListBlock element(s) (the list container itself, not its individual
    ListItemBlock children - see Select-MarkdownListItemBlock for that).
  .EXAMPLE
    PS> $doc | Select-MarkdownListBlock
    # Returns every list block in the document
  #>
  [CmdletBinding()]
  param(
    # The MarkdigDocument wrapper or raw MarkdownDocument
    [Parameter(
      Mandatory,
      ValueFromPipeline,
      Position = 0
    )]
    [object]$Element
  )
  begin {}
  process {
    # Unwrap if we received a MarkdigDocument wrapper
    if ($Element -is [MarkdigDocument]) {
      $mdDoc = $Element.Ast
    } elseif ($Element -is [MarkdownDocument]) {
      $mdDoc = $Element
    } else {
      throw (@(
        'Element must be a [MarkdigDocument]',
        'or [Markdig.Syntax.MarkdownDocument].',
        'Got:',
        $Element.GetType().FullName
      ) -join ' ')
    }

    $options = @{
      Element = $mdDoc
      Type    = 'Markdig.Syntax.ListBlock'
    }
    try {
      Select-MarkdigDescendant @options
    } catch {
      $PSCmdlet.ThrowTerminatingError($PSItem)
    }
  }
  end {}
}

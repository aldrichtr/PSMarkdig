
using namespace System.Management.Automation
using namespace Markdig.Syntax
using namespace Markdig.Extensions.Tables

function Select-MarkdownTableBlock {
  <#
  .SYNOPSIS
    Return the table block(s) in a parsed markdown document.
  .DESCRIPTION
    Accepts a [MarkdigDocument] wrapper or raw [MarkdownDocument] and returns each
    Markdig.Extensions.Tables.Table element (the table container itself, not its individual
    TableRow children - see Select-MarkdownTableRowBlock for that) wrapped in a
    [MarkdigElement] (see ADR-0015). Table is itself IEnumerable (ContainerBlock :
    IList<Block>), so returning it directly would let PowerShell's pipeline unroll it
    into its own rows; MarkdigElement prevents that for every caller, including one
    that pipes a captured variable.
  .EXAMPLE
    PS> $doc | Select-MarkdownTableBlock
    # Returns every table block in the document, each wrapped in a MarkdigElement
  #>
  [Alias('Select-MarkdownTable')]
  [CmdletBinding()]
  [OutputType([MarkdigElement])]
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
      $document = $Element
      $mdDoc = $Element.Ast
    } elseif ($Element -is [MarkdownDocument]) {
      $document = $null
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
      Type    = 'Markdig.Extensions.Tables.Table'
    }
    try {
      # @(...) wrap is required: Select-MarkdigDescendant already comma-wraps a single
      # enumerable match (e.g. Table) so its own output stream carries exactly one
      # item, but `foreach ($x in (cmd))` re-enumerates that single item directly if it
      # is itself IEnumerable, undoing the comma-wrap. @(...) prevents that.
      foreach ($table in @(Select-MarkdigDescendant @options)) {
        [MarkdigElement]::new($table, $document)
      }
    } catch {
      $PSCmdlet.ThrowTerminatingError($PSItem)
    }
  }
  end {}
}

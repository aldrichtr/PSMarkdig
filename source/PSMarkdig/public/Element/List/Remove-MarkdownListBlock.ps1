
using namespace Markdig.Syntax

function Remove-MarkdownListBlock {
  <#
  .SYNOPSIS
    Remove a list from the document AST.
  .DESCRIPTION
    Removes the specified ListBlock from its parent container using Markdig's
    built-in Remove() helper, which handles parent/child ownership correctly.
  .EXAMPLE
    $doc | Select-MarkdownListBlock | Remove-MarkdownListBlock
    # Remove every list from the document
  .NOTES
    Markdig.Syntax.ListBlock implements IList<Block> (it is itself an IEnumerable of its
    ListItemBlock children). PowerShell's pipe operator enumerates any IEnumerable value
    that is the direct left-hand side of `|`, so piping a *stored* ListBlock variable
    (`$list = ...; $list | Remove-MarkdownListBlock`) unrolls it into its ListItemBlocks
    before this function ever sees it, and binding fails. This is standard PowerShell
    pipe semantics, not specific to this function, and cannot be fixed on the receiving
    end. Use an unbroken pipeline chain (`$doc | Select-MarkdownListBlock | Remove-MarkdownListBlock`)
    or pass the ListBlock as an argument (`Remove-MarkdownListBlock $list` /
    `Remove-MarkdownListBlock -List $list`) instead.
  #>
  [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
  param(
    # The ListBlock to remove
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [ListBlock]$List
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $description = "list of $($List.Count) item(s) at line $($List.Line)"

    if ($PSCmdlet.ShouldProcess($description, 'Remove list')) {
      Write-Debug "Removing list: $description"
      # Markdig's Block.Remove() handles parent/child cleanup
      $List.Remove()
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}


function Remove-MarkdownYamlFrontMatterBlock {
  <#
  .SYNOPSIS
    Delete the YAML frontmatter block from the document
  .DESCRIPTION
    Finds the YAML front matter block in the given document and removes it from
    the document's AST in place. If the document has no front matter block,
    nothing happens.
  #>
  [CmdletBinding(SupportsShouldProcess)]
  param(
    # The Document to remove frontmatter from
    [Parameter(
      ValueFromPipeline
    )]
    [MarkdigDocument]$Document
  )
  begin {}
  process {
    $fm = $Document | Select-MarkdownYamlFrontMatterBlock
    if ($null -ne $fm) {
      if ($PSCmdlet.ShouldProcess("YAML front matter block", "Remove")) {
      try {
        $success = $Document.Ast.Remove($fm)
        if ($success) {
          Write-Verbose 'Removed Frontmatter from document'
        }
      } catch {
        $PSCmdlet.ThrowTerminatingError($PSItem)
      }
      }
    }
  }
  end {}
}

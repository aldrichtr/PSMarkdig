
function Remove-MarkdownYamlFrontMatterBlock {
  <#
  .SYNOPSIS
    Delete the YAML frontmatter block from the document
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
          $Document.MarkModified()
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

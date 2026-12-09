
function ConvertFrom-MarkdownHeadingBlock {
  <#
  .SYNOPSIS
    Convert a heading block's inline content into plain text.
  .DESCRIPTION
    Walks the HeadingBlock's inline content and concatenates it into a string. If a
    LinkInline is encountered, its markdown link syntax is recreated (`[text](url)`)
    unless -NoLink is given, in which case only the link's text is kept.
  .EXAMPLE
    $heading | ConvertFrom-MarkdownHeadingBlock

  .EXAMPLE
    $heading | ConvertFrom-MarkdownHeadingBlock -NoLink
  #>
  [Alias('Format-HeadingText')]
  [CmdletBinding()]
  param(
    [Parameter(
      ValueFromPipeline
    )]
    [Markdig.Syntax.HeadingBlock]$Heading,

    # Return the text only without link markup
    [Parameter(
    )]
    [switch]$NoLink
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $headingText = ''

    if ($null -ne $Heading.Inline) {
      $child = $Heading.Inline.FirstChild
      while ($null -ne $child) {
        if ($child -is [Markdig.Syntax.Inlines.LinkInline]) {
          if ($NoLink) {
            $headingText += $child.FirstChild.Content.ToString()
          } else {
            Write-Debug ' - creating link text'
            $headingText += ( -join ('[', $child.FirstChild.Content.ToString(), ']'))
            $headingText += ( -join ('(', $child.Url, ')' ))
            Write-Debug "    - $headingText"
          }
        } else {
          $headingText += $child.Content.ToString()
        }
        $child = $child.NextSibling
      }
    }

    $headingText
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}


function ConvertFrom-MarkdownParagraphBlock {
  <#
  .SYNOPSIS
    Convert a paragraph block's inline content into plain text.
  .DESCRIPTION
    Walks the ParagraphBlock's inline content and concatenates it into a
    string. If a LinkInline is encountered, its markdown link syntax is
    recreated (`[text](url)`) unless -NoLink is given, in which case only
    the link's text is kept.
  .EXAMPLE
    $paragraph | ConvertFrom-MarkdownParagraphBlock

  .EXAMPLE
    $paragraph | ConvertFrom-MarkdownParagraphBlock -NoLink
  #>
  [Alias('Format-ParagraphText')]
  [CmdletBinding()]
  param(
    [Parameter(
      ValueFromPipeline
    )]
    [Markdig.Syntax.ParagraphBlock]$Paragraph,

    # Return the text only without link markup
    [Parameter(
    )]
    [switch]$NoLink
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $paragraphText = ''

    if ($null -ne $Paragraph.Inline) {
      $child = $Paragraph.Inline.FirstChild
      while ($null -ne $child) {
        if ($child -is [Markdig.Syntax.Inlines.LinkInline]) {
          if ($NoLink) {
            $paragraphText += $child.FirstChild.Content.ToString()
          } else {
            Write-Debug ' - creating link text'
            $paragraphText += ( -join ('[', $child.FirstChild.Content.ToString(), ']'))
            $paragraphText += ( -join ('(', $child.Url, ')' ))
            Write-Debug "    - $paragraphText"
          }
        } elseif ($child -is [Markdig.Syntax.Inlines.LineBreakInline]) {
          # A soft/hard line break within or at the end of the paragraph's
          # content (e.g. multi-line input, or trailing break added when
          # followed by another block); not part of the text itself.
        } else {
          $paragraphText += $child.Content.ToString()
        }
        $child = $child.NextSibling
      }
    }

    $paragraphText
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

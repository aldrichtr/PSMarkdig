
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines
using namespace Markdig.Extensions.TaskLists

function ConvertFrom-MarkdownListItemBlock {
  <#
  .SYNOPSIS
    Convert a list item block's inline content into plain text.
  .DESCRIPTION
    Walks the ListItemBlock's paragraph content and concatenates it into a
    string. If a LinkInline is encountered, its markdown link syntax is
    recreated (`[text](url)`) unless -NoLink is given, in which case only
    the link's text is kept. A task-list checkbox is rendered as its
    markdown source ("[ ] " or "[x] ") so the returned text reflects what
    was actually written, matching Select-MarkdownListItemBlock's own
    -Checked/-Unchecked filtering.

  .EXAMPLE
    $item | ConvertFrom-MarkdownListItemBlock

  .EXAMPLE
    $item | ConvertFrom-MarkdownListItemBlock -NoLink
  #>
  [CmdletBinding()]
  param(
    # The ListItemBlock, wrapped in a MarkdigElement (see ADR-0015)
    [Parameter(
      ValueFromPipeline
    )]
    [MarkdigElement]$ListItem,

    # Return the text only without link markup
    [Parameter()]
    [switch]$NoLink
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $itemText = ''

    $rawItem = $ListItem.Element
    $paragraph = $rawItem[0]
    if ($null -ne $paragraph -and $paragraph -is [ParagraphBlock] -and $null -ne $paragraph.Inline) {
      $child = $paragraph.Inline.FirstChild
      while ($null -ne $child) {
        if ($child -is [LinkInline]) {
          if ($NoLink) {
            $itemText += $child.FirstChild.Content.ToString()
          } else {
            Write-Debug ' - creating link text'
            $itemText += ( -join ('[', $child.FirstChild.Content.ToString(), ']'))
            $itemText += ( -join ('(', $child.Url, ')' ))
            Write-Debug "    - $itemText"
          }
        } elseif ($child -is [TaskList]) {
          $itemText += if ($child.Checked) { '[x]' } else { '[ ]' }
        } elseif ($child -is [LineBreakInline]) {
          # Trailing hard line break added for roundtrip rendering; not part of the text
        } else {
          $itemText += $child.Content.ToString()
        }
        $child = $child.NextSibling
      }
    }

    $itemText
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

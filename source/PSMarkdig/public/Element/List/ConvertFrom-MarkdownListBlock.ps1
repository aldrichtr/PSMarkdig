
using namespace Markdig.Syntax
using namespace Markdig.Syntax.Inlines

function ConvertFrom-MarkdownListBlock {
  <#
  .SYNOPSIS
    Convert a list block into plain data describing its style and items.
  .DESCRIPTION
    Walks a ListBlock's style properties (IsOrdered, BulletType, OrderedStart,
    OrderedDelimiter, IsLoose) and each ListItemBlock's inline content, converting the
    inline content of each item into plain text the same way
    ConvertFrom-MarkdownHeadingBlock does (recreating markdown link syntax unless
    -NoLink is given). Returns a [PSCustomObject] by default; -AsHashtable returns a
    [hashtable] instead (see the "Return objects or hashtables" idiom).

    Unlike ConvertFrom-MarkdownHeadingBlock's inline walker, this recurses into any
    ContainerInline (e.g. EmphasisInline for *italic*/**bold**) instead of reading its
    Content property directly - PowerShell resolves an unrecognized Content access on a
    ContainerInline by enumerating its children and collecting each child's own
    Content, which happens to produce a plausible-looking string for a single level of
    nesting but silently returns the children's un-joined values (stringified as
    'System.Object[]') for anything nested two levels deep.
  .EXAMPLE
    $doc | Select-MarkdownListBlock | ConvertFrom-MarkdownListBlock

  .EXAMPLE
    $doc | Select-MarkdownListBlock | ConvertFrom-MarkdownListBlock -AsHashtable -NoLink
  #>
  [CmdletBinding()]
  param(
    # The ListBlock (wrapped in a MarkdigElement, see ADR-0015) to convert
    [Parameter(
      ValueFromPipeline
    )]
    [MarkdigElement]$List,

    # Return the link text only, without recreating markdown link syntax
    [Parameter()]
    [switch]$NoLink,

    # Return a hashtable instead of a PSCustomObject
    [Parameter()]
    [switch]$AsHashtable
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"

    # Recursively renders an inline chain (e.g. a ParagraphBlock's .Inline) to plain
    # text. Any ContainerInline (EmphasisInline, LinkInline, ...) is recursed into
    # rather than read via its own .Content - see .DESCRIPTION.
    function Convert-InlineChainToText {
      param(
        [Inline]$Inline,
        [switch]$NoLink
      )
      $text = ''
      $child = $Inline.FirstChild
      while ($null -ne $child) {
        if ($child -is [LinkInline]) {
          $linkText = Convert-InlineChainToText -Inline $child -NoLink:$NoLink
          if ($NoLink) {
            $text += $linkText
          } else {
            $text += ( -join ('[', $linkText, '](', $child.Url, ')'))
          }
        } elseif ($child -is [ContainerInline]) {
          $text += Convert-InlineChainToText -Inline $child -NoLink:$NoLink
        } elseif ($child -is [LineBreakInline]) {
          # Trailing hard line break added for roundtrip rendering; not part of the text
        } else {
          $text += $child.Content.ToString()
        }
        $child = $child.NextSibling
      }
      $text
    }
  }
  process {
    $listBlock = $List.Element

    $items = foreach ($item in $listBlock) {
      $paragraph = $item[0]
      if ($null -ne $paragraph -and $paragraph -is [ParagraphBlock] -and $null -ne $paragraph.Inline) {
        Convert-InlineChainToText -Inline $paragraph.Inline -NoLink:$NoLink
      } else {
        ''
      }
    }

    $listInfo = @{
      IsOrdered        = $listBlock.IsOrdered
      BulletType       = $listBlock.BulletType
      OrderedStart     = $listBlock.OrderedStart
      OrderedDelimiter = $listBlock.OrderedDelimiter
      IsLoose          = $listBlock.IsLoose
      Items            = @($items)
    }

    if ($AsHashtable) {
      $listInfo
    } else {
      $listInfo['PSTypeName'] = 'PSMarkdig.ListInfo'
      [PSCustomObject]$listInfo
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

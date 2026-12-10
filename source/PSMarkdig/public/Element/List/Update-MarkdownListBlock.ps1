
using namespace Markdig.Helpers
using namespace Markdig.Syntax

function Update-MarkdownListBlock {
  <#
  .SYNOPSIS
    Modify an existing list's style in place.
  .DESCRIPTION
    Changes the style of an existing ListBlock in the AST - whether it is ordered or
    unordered, its bullet/delimiter characters, its starting number, and whether it is
    loose - leaving anything not specified untouched. Accepts a ListBlock from the
    pipeline (e.g., from Select-MarkdownListBlock).

    Unlike Add-MarkdownListBlock/ConvertTo-MarkdownListBlock (which build a brand new list
    by reparsing generated markdown source), this mutates the existing ListBlock and its
    ListItemBlock children directly - renumbering ordered items and/or stamping each
    item's SourceBullet (consumed verbatim by Markdig's RoundtripRenderer) so the
    rendered output reflects the new style.
  .EXAMPLE
    $doc | Select-MarkdownListBlock | Update-MarkdownListBlock -Ordered -StartNumber 1
    # Convert every list in the document to an ordered list starting at 1

  .EXAMPLE
    $doc | Select-MarkdownListBlock | Update-MarkdownListBlock -BulletType '*'
    # Change every unordered list's bullet character to '*'
  .NOTES
    -Loose/-Tight only set ListBlock.IsLoose; the Roundtrip renderer used by
    Write-MarkdownElement derives spacing from the document's actual source lines, not
    from IsLoose, so this does not change the rendered markdown. It is provided because
    IsLoose is otherwise consulted by Markdig's own HTML renderer.
  #>
  [CmdletBinding(SupportsShouldProcess)]
  [OutputType([MarkdigElement])]
  param(
    # The ListBlock to modify, wrapped in a MarkdigElement (see ADR-0015)
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [MarkdigElement]$List,

    # Make the list ordered (numbered)
    [Parameter()]
    [switch]$Ordered,

    # Make the list unordered (bulleted)
    [Parameter()]
    [switch]$Unordered,

    # The bullet character for an unordered list, or the marker character for an
    # ordered list (Markdig stores both as BulletType; e.g. '1' for ordered lists)
    [Parameter()]
    [char]$BulletType,

    # The starting number for an ordered list; also renumbers each item in order
    [Parameter()]
    [int]$StartNumber,

    # The delimiter following the number in an ordered list
    [Parameter()]
    [ValidateSet('.', ')')]
    [char]$OrderedDelimiter,

    # Make the list loose (blank line between items) or tight. Only affects
    # ListBlock.IsLoose (consulted by HTML rendering); the roundtrip markdown renderer
    # is unaffected - see .NOTES
    [Parameter()]
    [switch]$Loose,

    [Parameter()]
    [switch]$Tight,

    # Pass through the ListBlock on the pipeline
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $listBlock = $List.Element
    $description = "list of $($listBlock.Count) item(s) at line $($listBlock.Line)"

    if ($PSCmdlet.ShouldProcess($description, 'Modify list')) {
      if ($Ordered -and $Unordered) {
        $PSCmdlet.ThrowTerminatingError(
          [System.Management.Automation.ErrorRecord]::new(
            [System.ArgumentException]::new('-Ordered and -Unordered cannot both be specified.'),
            'MarkdownListBlockConflictingStyle',
            [System.Management.Automation.ErrorCategory]::InvalidArgument,
            $listBlock
          ))
      }

      if ($Ordered) {
        Write-Debug 'Changing list to ordered'
        $listBlock.IsOrdered = $true
        if (-not $PSBoundParameters.ContainsKey('BulletType')) {
          $listBlock.BulletType = '1'
        }
        # An unordered list never had an OrderedDelimiter, so it defaults to the null
        # char - the Roundtrip renderer would then emit a bare, delimiter-less number.
        # Default to '.' (the common case) unless the caller gave their own.
        if (-not $PSBoundParameters.ContainsKey('OrderedDelimiter') -and $listBlock.OrderedDelimiter -eq [char]0) {
          $listBlock.OrderedDelimiter = '.'
        }
      } elseif ($Unordered) {
        Write-Debug 'Changing list to unordered'
        $listBlock.IsOrdered = $false
        if (-not $PSBoundParameters.ContainsKey('BulletType')) {
          $listBlock.BulletType = '-'
        }
      }

      if ($PSBoundParameters.ContainsKey('BulletType')) {
        Write-Debug "Changing bullet type to '$BulletType'"
        $listBlock.BulletType = $BulletType
      }

      if ($PSBoundParameters.ContainsKey('OrderedDelimiter')) {
        Write-Debug "Changing ordered delimiter to '$OrderedDelimiter'"
        $listBlock.OrderedDelimiter = $OrderedDelimiter
      }

      if ($Loose -and $Tight) {
        $PSCmdlet.ThrowTerminatingError(
          [System.Management.Automation.ErrorRecord]::new(
            [System.ArgumentException]::new('-Loose and -Tight cannot both be specified.'),
            'MarkdownListBlockConflictingSpacing',
            [System.Management.Automation.ErrorCategory]::InvalidArgument,
            $listBlock
          ))
      }

      if ($Loose) {
        $listBlock.IsLoose = $true
      } elseif ($Tight) {
        $listBlock.IsLoose = $false
      }

      $needsRenumber = $PSBoundParameters.ContainsKey('StartNumber') -or $Ordered
      if ($listBlock.IsOrdered -and $needsRenumber) {
        $start = if ($PSBoundParameters.ContainsKey('StartNumber')) {
          $StartNumber
        } elseif ([int]::TryParse($listBlock.OrderedStart, [ref]$null) -and $listBlock.OrderedStart) {
          [int]$listBlock.OrderedStart
        } else {
          1
        }
        Write-Debug "Renumbering ordered list starting at $start"
        $listBlock.OrderedStart = "$start"
        $listBlock.DefaultOrderedStart = "$start"
        $i = $start
        foreach ($item in $listBlock) {
          $item.Order = $i
          $item.SourceBullet = [StringSlice]::new("$i")
          $i++
        }
      }
    }

    if ($PassThru) {
      [MarkdigElement]::new($listBlock, $List.Document)
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

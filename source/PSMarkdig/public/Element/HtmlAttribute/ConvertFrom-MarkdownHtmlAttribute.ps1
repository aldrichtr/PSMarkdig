
using namespace Markdig.Renderers.Html

function ConvertFrom-MarkdownHtmlAttribute {
  <#
  .SYNOPSIS
    Convert HTML attributes into a plain PowerShell object.
  .DESCRIPTION
    Converts a Markdig.Renderers.Html.HtmlAttributes (e.g. from Select-MarkdownHtmlAttribute)
    into a plain PowerShell representation with Id/Classes/Properties fields. Returns a
    [PSCustomObject] by default; -AsHashtable or -Ordered return a [hashtable]/[ordered]
    dictionary instead. Properties is always a [hashtable] of key/value pairs (duplicate
    keys in the underlying Markdig object keep only the last value).
  .EXAMPLE
    $doc | Select-MarkdownHeadingBlock | Select-Object -First 1 | Select-MarkdownHtmlAttribute | ConvertFrom-MarkdownHtmlAttribute
  #>
  [CmdletBinding()]
  param(
    # The HtmlAttributes to convert
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [Markdig.Renderers.Html.HtmlAttributes]$Attributes,

    # Optionally return a hashtable instead of an object
    [Parameter()]
    [switch]$AsHashtable,

    # Optionally return an Ordered Dictionary instead of an object
    [Parameter()]
    [switch]$Ordered
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $properties = @{}
    if ($null -ne $Attributes.Properties) {
      foreach ($pair in $Attributes.Properties) {
        $properties[$pair.Key] = $pair.Value
      }
    }

    $result = [ordered]@{
      Id         = $Attributes.Id
      Classes    = @($Attributes.Classes)
      Properties = $properties
    }

    if ($AsHashtable) {
      [hashtable]$result
    } elseif ($Ordered) {
      $result
    } else {
      $result['PSTypeName'] = 'PSMarkdig.HtmlAttribute'
      [PSCustomObject]$result
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

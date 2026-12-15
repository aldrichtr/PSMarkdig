
using namespace Markdig.Renderers.Html

function ConvertTo-MarkdownHtmlAttribute {
  <#
  .SYNOPSIS
    Convert a plain PowerShell object into a detached HtmlAttributes.
  .DESCRIPTION
    Builds a Markdig.Renderers.Html.HtmlAttributes from -Id/-Class/-Property, or from a
    single -InputObject (a [hashtable] or [PSCustomObject] with Id/Classes/Properties
    fields, such as one returned by ConvertFrom-MarkdownHtmlAttribute). The result is not
    attached to any element - use Add-MarkdownHtmlAttribute or Set-MarkdownHtmlAttribute to
    attach it.
  .EXAMPLE
    $attrs = ConvertTo-MarkdownHtmlAttribute -Id 'intro' -Class 'lead', 'highlighted'
    $doc | Select-MarkdownHeadingBlock | Select-Object -First 1 | Set-MarkdownHtmlAttribute -Id $attrs.Id -Class $attrs.Classes

  .EXAMPLE
    @{ Id = 'intro'; Classes = @('lead') } | ConvertTo-MarkdownHtmlAttribute
  #>
  [CmdletBinding(DefaultParameterSetName = 'Fields')]
  [OutputType([Markdig.Renderers.Html.HtmlAttributes])]
  param(
    # A hashtable or object with Id/Classes/Properties fields to convert
    [Parameter(
      ParameterSetName = 'InputObject',
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [object]$InputObject,

    # The id
    [Parameter(ParameterSetName = 'Fields')]
    [string]$Id,

    # One or more classes
    [Parameter(ParameterSetName = 'Fields')]
    [string[]]$Class,

    # Properties as key = value
    [Parameter(ParameterSetName = 'Fields')]
    [hashtable]$Property
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    $newAttrs = [HtmlAttributes]::new()

    if ($PSCmdlet.ParameterSetName -eq 'InputObject') {
      if ($InputObject -is [hashtable] -or $InputObject -is [System.Collections.Specialized.OrderedDictionary]) {
        $newAttrs.Id = $InputObject['Id']
        $classes = $InputObject['Classes']
        $properties = $InputObject['Properties']
      } else {
        $newAttrs.Id = $InputObject.Id
        $classes = $InputObject.Classes
        $properties = $InputObject.Properties
      }

      foreach ($c in @($classes)) {
        if ($null -ne $c) { $newAttrs.AddClass($c) }
      }

      if ($null -ne $properties) {
        foreach ($key in $properties.Keys) {
          $newAttrs.AddProperty($key, $properties[$key])
        }
      }
    } else {
      $newAttrs.Id = $Id

      foreach ($c in $Class) {
        $newAttrs.AddClass($c)
      }

      if ($null -ne $Property) {
        foreach ($key in $Property.Keys) {
          $newAttrs.AddProperty($key, $Property[$key])
        }
      }
    }

    $newAttrs
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

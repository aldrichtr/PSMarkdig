
using namespace Markdig.Syntax
using namespace Markdig.Renderers.Html

function Update-MarkdownHtmlAttribute {
  <#
  .SYNOPSIS
    Modify an existing element's HTML attributes in place.
  .DESCRIPTION
    Changes the id, classes, and/or properties of the HtmlAttributes attached to the given
    element, leaving anything not specified untouched - unlike Add-MarkdownHtmlAttribute
    (which never overwrites existing values) or Set-MarkdownHtmlAttribute (which replaces
    the whole HtmlAttributes wholesale). -Id overwrites the id. -Class replaces the entire
    list of classes (pass an empty array to clear it). -Property merges keys into the
    existing properties, overwriting any key already present. Creates attributes if none
    exist yet.
  .EXAMPLE
    $doc | Select-MarkdownHeadingBlock | Select-Object -First 1 | Update-MarkdownHtmlAttribute -Id 'new-id'
    # Changes only the id, leaving classes/properties untouched
  #>
  [CmdletBinding(
    SupportsShouldProcess
  )]
  [OutputType([Markdig.Renderers.Html.HtmlAttributes])]
  param(
    # The MarkdigDocument wrapper, a MarkdigElement, or raw MarkdownObject to modify
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [object]$Element,

    # New id (overwrites any existing id)
    [Parameter()]
    [string]$Id,

    # New class list (overwrites the entire existing class list)
    [Parameter()]
    [string[]]$Class,

    # Properties to merge in as key = value (overwrites the value of an existing key)
    [Parameter()]
    [hashtable]$Property,

    # Pass through the resulting HtmlAttributes
    [Parameter()]
    [switch]$PassThru
  )
  begin {
    Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
  process {
    # Unwrap if we received a MarkdigDocument or MarkdigElement wrapper
    if ($Element -is [MarkdigDocument]) {
      $mdObject = $Element.Ast
    } elseif ($Element -is [MarkdigElement]) {
      $mdObject = $Element.Element
    } elseif ($Element -is [MarkdownObject]) {
      $mdObject = $Element
    } else {
      throw "Element must be a [MarkdigDocument], [MarkdigElement], or [Markdig.Syntax.MarkdownObject]. Got: $($Element.GetType().FullName)"
    }

    $description = "HTML attributes on $($mdObject.GetType().Name) at line $($mdObject.Line)"
    if ($PSCmdlet.ShouldProcess($description, 'Update')) {
      # GetAttributes() creates and attaches a new, empty HtmlAttributes when none exists.
      $attrs = [HtmlAttributesExtensions]::GetAttributes($mdObject)

      if ($PSBoundParameters.ContainsKey('Id')) {
        $attrs.Id = $Id
      }

      if ($PSBoundParameters.ContainsKey('Class')) {
        $attrs.Classes = [System.Collections.Generic.List[string]]::new()
        foreach ($c in $Class) {
          $attrs.AddClass($c)
        }
      }

      if ($null -ne $Property) {
        foreach ($key in $Property.Keys) {
          if ($null -ne $attrs.Properties) {
            $existing = @($attrs.Properties | Where-Object Key -eq $key)
            foreach ($pair in $existing) {
              [void]$attrs.Properties.Remove($pair)
            }
          }
          $attrs.AddProperty($key, $Property[$key])
        }
      }

      if ($PassThru) {
        $attrs
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}


using namespace Markdig.Syntax
using namespace Markdig.Renderers.Html

function Add-MarkdownHtmlAttribute {
  <#
  .SYNOPSIS
    Add a class, property, or id to a markdown element's HTML attributes.
  .DESCRIPTION
    Adds to the HtmlAttributes attached to the given element (the `{#id .class key=value}`
    generic-attribute syntax), creating one if none is attached yet. Additive only: an
    existing -Id is left unchanged, classes already present are not duplicated, and
    properties already present keep their existing value. Use Set-MarkdownHtmlAttribute to
    overwrite wholesale, or Update-MarkdownHtmlAttribute to overwrite specific fields.
  .EXAMPLE
    $doc | Select-MarkdownHeadingBlock | Select-Object -First 1 | Add-MarkdownHtmlAttribute -Class 'intro'
    # Adds the "intro" class to the first heading, keeping any existing attributes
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

    # The id to set, only if the element does not already have one
    [Parameter()]
    [string]$Id,

    # One or more classes to add (duplicates of an existing class are ignored)
    [Parameter()]
    [string[]]$Class,

    # Properties to add as key = value (an existing key's value is left unchanged)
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
    if ($PSCmdlet.ShouldProcess($description, 'Add')) {
      # GetAttributes() (unlike TryGetAttributes()) creates and attaches a new, empty
      # HtmlAttributes to $mdObject when none exists yet, so there is always an instance
      # to add to.
      $attrs = [HtmlAttributesExtensions]::GetAttributes($mdObject)

      if ($PSBoundParameters.ContainsKey('Id') -and [string]::IsNullOrEmpty($attrs.Id)) {
        $attrs.Id = $Id
      }

      foreach ($c in $Class) {
        $attrs.AddClass($c)
      }

      if ($null -ne $Property) {
        foreach ($key in $Property.Keys) {
          $attrs.AddPropertyIfNotExist($key, $Property[$key])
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

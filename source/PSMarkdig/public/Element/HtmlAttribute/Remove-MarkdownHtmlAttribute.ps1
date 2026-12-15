
using namespace Markdig.Syntax
using namespace Markdig.Renderers.Html

function Remove-MarkdownHtmlAttribute {
  <#
  .SYNOPSIS
    Remove a class, property, id, or all HTML attributes from a markdown element.
  .DESCRIPTION
    Removes parts of the HtmlAttributes attached to the given element (the
    `{#id .class key=value}` generic-attribute syntax). -Class removes one or more
    classes, -Property removes one or more property keys, -Id clears the id. -All
    detaches the entire HtmlAttributes from the element. Does nothing if the element has
    no attributes attached.
  .EXAMPLE
    $doc | Select-MarkdownHeadingBlock | Select-Object -First 1 | Remove-MarkdownHtmlAttribute -Class 'intro'
    # Removes the "intro" class from the first heading, keeping any other attributes

  .EXAMPLE
    $doc | Select-MarkdownHeadingBlock | Select-Object -First 1 | Remove-MarkdownHtmlAttribute -All
    # Detaches all HTML attributes from the first heading
  #>
  [CmdletBinding(
    SupportsShouldProcess,
    ConfirmImpact = 'Medium'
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

    # Clear the id
    [Parameter()]
    [switch]$Id,

    # One or more classes to remove
    [Parameter()]
    [string[]]$Class,

    # One or more property keys to remove
    [Parameter()]
    [string[]]$Property,

    # Remove all HTML attributes from the element, rather than specific parts
    [Parameter()]
    [switch]$All,

    # Pass through the resulting HtmlAttributes (nothing, if -All removed them)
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

    $attrs = [HtmlAttributesExtensions]::TryGetAttributes($mdObject)
    if ($null -eq $attrs) {
      Write-Debug 'Element has no HTML attributes; nothing to remove'
      return
    }

    $description = "HTML attributes on $($mdObject.GetType().Name) at line $($mdObject.Line)"

    if ($All) {
      if ($PSCmdlet.ShouldProcess($description, 'Remove all')) {
        [HtmlAttributesExtensions]::SetAttributes($mdObject, $null)
      }
      return
    }

    if ($PSCmdlet.ShouldProcess($description, 'Remove')) {
      if ($Id) {
        $attrs.Id = $null
      }

      foreach ($c in $Class) {
        if ($null -ne $attrs.Classes) {
          [void]$attrs.Classes.Remove($c)
        }
      }

      foreach ($key in $Property) {
        if ($null -ne $attrs.Properties) {
          $toRemove = @($attrs.Properties | Where-Object Key -eq $key)
          foreach ($pair in $toRemove) {
            [void]$attrs.Properties.Remove($pair)
          }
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

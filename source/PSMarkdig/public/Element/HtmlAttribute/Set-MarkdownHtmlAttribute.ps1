
using namespace Markdig.Syntax
using namespace Markdig.Renderers.Html

function Set-MarkdownHtmlAttribute {
  <#
  .SYNOPSIS
    Overwrite a markdown element's HTML attributes wholesale.
  .DESCRIPTION
    Replaces whatever HtmlAttributes are attached to the given element (the
    `{#id .class key=value}` generic-attribute syntax) with a new one built from -Id,
    -Class, and -Property. Unlike Update-MarkdownHtmlAttribute (which merges, leaving
    unspecified fields untouched) or Add-MarkdownHtmlAttribute (which never overwrites
    existing values), any field not given here is cleared - matching Set-* overwrite
    semantics (see AGENTS.md). Pass no -Id/-Class/-Property to clear all attributes down
    to an empty HtmlAttributes.
  .EXAMPLE
    $doc | Select-MarkdownHeadingBlock | Select-Object -First 1 | Set-MarkdownHtmlAttribute -Id 'intro' -Class 'lead'
    # Replaces the first heading's attributes entirely with Id=intro, Classes=[lead]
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

    # The new id (omit to clear it)
    [Parameter()]
    [string]$Id,

    # The new class list (omit to clear it)
    [Parameter()]
    [string[]]$Class,

    # The new properties as key = value (omit to clear them)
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
    if ($PSCmdlet.ShouldProcess($description, 'Set')) {
      $newAttrs = [HtmlAttributes]::new()
      $newAttrs.Id = $Id

      foreach ($c in $Class) {
        $newAttrs.AddClass($c)
      }

      if ($null -ne $Property) {
        foreach ($key in $Property.Keys) {
          $newAttrs.AddProperty($key, $Property[$key])
        }
      }

      # Replaces whatever HtmlAttributes was attached (if any) wholesale.
      [HtmlAttributesExtensions]::SetAttributes($mdObject, $newAttrs)

      if ($PassThru) {
        $newAttrs
      }
    }
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

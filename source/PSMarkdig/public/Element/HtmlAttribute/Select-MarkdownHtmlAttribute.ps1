
using namespace Markdig.Syntax
using namespace Markdig.Renderers.Html

function Select-MarkdownHtmlAttribute {
  <#
  .SYNOPSIS
    Get the HTML attributes attached to a markdown element.
  .DESCRIPTION
    Returns the Markdig.Renderers.Html.HtmlAttributes attached to the given element (the
    `{#id .class key=value}` generic-attribute syntax), or $null if none are attached. Accepts
    a [MarkdigDocument] wrapper, a [MarkdigElement] wrapper (e.g. a ListItemBlock from
    Select-MarkdownListItemBlock), or a raw [MarkdownObject].

    HtmlAttributes itself is a plain object - it is neither enumerable nor a MarkdownObject -
    so, unlike ListBlock/ListItemBlock (see ADR-0015), it does not need the [MarkdigElement]
    wrapper and is returned directly.
  .EXAMPLE
    $doc | Select-MarkdownHeadingBlock | Select-Object -First 1 | Select-MarkdownHtmlAttribute
    # Returns the HtmlAttributes attached to the first heading, or $null

  .EXAMPLE
    $doc | Select-MarkdownListItemBlock | Select-MarkdownHtmlAttribute
    # Returns the HtmlAttributes (if any) attached to each list item
  #>
  [CmdletBinding()]
  [OutputType([Markdig.Renderers.Html.HtmlAttributes])]
  param(
    # The MarkdigDocument wrapper, a MarkdigElement, or raw MarkdownObject to inspect
    [Parameter(
      Mandatory,
      Position = 0,
      ValueFromPipeline
    )]
    [object]$Element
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

    [HtmlAttributesExtensions]::TryGetAttributes($mdObject)
  }
  end {
    Write-Debug "`n$('-' * 80)`n-- End $($MyInvocation.MyCommand.Name)`n$('-' * 80)"
  }
}

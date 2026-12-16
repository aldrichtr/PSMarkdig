---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: Select-MarkdownHtmlAttribute
---

# Select-MarkdownHtmlAttribute

## SYNOPSIS

Get the HTML attributes attached to a markdown element.

## SYNTAX

### __AllParameterSets

```
Select-MarkdownHtmlAttribute [-Element] <Object>
```

## ALIASES

None

## DESCRIPTION

Returns the Markdig.Renderers.Html.HtmlAttributes attached to the given element (the
`{#id .class key=value}` generic-attribute syntax), or $null if none are attached.
Accepts
a [MarkdigDocument] wrapper, a [MarkdigElement] wrapper (e.g.
a ListItemBlock from
Select-MarkdownListItemBlock), or a raw [MarkdownObject].

HtmlAttributes itself is a plain object - it is neither enumerable nor a MarkdownObject -
so, unlike ListBlock/ListItemBlock (see ADR-0015), it does not need the [MarkdigElement]
wrapper and is returned directly.

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownHeadingBlock | Select-Object -First 1 | Select-MarkdownHtmlAttribute
# Returns the HtmlAttributes attached to the first heading, or $null

### EXAMPLE 2

$doc | Select-MarkdownListItemBlock | Select-MarkdownHtmlAttribute
# Returns the HtmlAttributes (if any) attached to each list item

## PARAMETERS

### -Element

The MarkdigDocument wrapper, a MarkdigElement, or raw MarkdownObject to inspect

```yaml
Type: System.Object
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.Object

{{ Fill in the Description }}

## OUTPUTS

### Markdig.Renderers.Html.HtmlAttributes

{{ Fill in the Description }}

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


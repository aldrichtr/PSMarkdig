---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: ConvertFrom-MarkdownHtmlAttribute
---

# ConvertFrom-MarkdownHtmlAttribute

## SYNOPSIS

Convert HTML attributes into a plain PowerShell object.

## SYNTAX

### __AllParameterSets

```
ConvertFrom-MarkdownHtmlAttribute [-Attributes] <HtmlAttributes> [-AsHashtable] [-Ordered]
```

## ALIASES

None

## DESCRIPTION

Converts a Markdig.Renderers.Html.HtmlAttributes (e.g.
from Select-MarkdownHtmlAttribute)
into a plain PowerShell representation with Id/Classes/Properties fields.
Returns a
[PSCustomObject] by default; -AsHashtable or -Ordered return a [hashtable]/[ordered]
dictionary instead.
Properties is always a [hashtable] of key/value pairs (duplicate
keys in the underlying Markdig object keep only the last value).

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownHeadingBlock | Select-Object -First 1 | Select-MarkdownHtmlAttribute | ConvertFrom-MarkdownHtmlAttribute

## PARAMETERS

### -AsHashtable

Optionally return a hashtable instead of an object

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Attributes

The HtmlAttributes to convert

```yaml
Type: Markdig.Renderers.Html.HtmlAttributes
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

### -Ordered

Optionally return an Ordered Dictionary instead of an object

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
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

### Markdig.Renderers.Html.HtmlAttributes

{{ Fill in the Description }}

## OUTPUTS

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


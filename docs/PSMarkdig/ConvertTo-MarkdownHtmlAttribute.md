---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: ConvertTo-MarkdownHtmlAttribute
---

# ConvertTo-MarkdownHtmlAttribute

## SYNOPSIS

Convert a plain PowerShell object into a detached HtmlAttributes.

## SYNTAX

### Fields (Default)

```
ConvertTo-MarkdownHtmlAttribute [-Id <string>] [-Class <string[]>] [-Property <hashtable>]
```

### InputObject

```
ConvertTo-MarkdownHtmlAttribute [-InputObject] <Object>
```

## ALIASES

None

## DESCRIPTION

Builds a Markdig.Renderers.Html.HtmlAttributes from -Id/-Class/-Property, or from a
single -InputObject (a [hashtable] or [PSCustomObject] with Id/Classes/Properties
fields, such as one returned by ConvertFrom-MarkdownHtmlAttribute).
The result is not
attached to any element - use Add-MarkdownHtmlAttribute or Set-MarkdownHtmlAttribute to
attach it.

## EXAMPLES

### EXAMPLE 1

$attrs = ConvertTo-MarkdownHtmlAttribute -Id 'intro' -Class 'lead', 'highlighted'
$doc | Select-MarkdownHeadingBlock | Select-Object -First 1 | Set-MarkdownHtmlAttribute -Id $attrs.Id -Class $attrs.Classes

### EXAMPLE 2

@{ Id = 'intro'; Classes = @('lead') } | ConvertTo-MarkdownHtmlAttribute

## PARAMETERS

### -Class

One or more classes

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Fields
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Id

The id

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Fields
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -InputObject

A hashtable or object with Id/Classes/Properties fields to convert

```yaml
Type: System.Object
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: InputObject
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Property

Properties as key = value

```yaml
Type: System.Collections.Hashtable
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Fields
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

### System.Object

{{ Fill in the Description }}

## OUTPUTS

### Markdig.Renderers.Html.HtmlAttributes

{{ Fill in the Description }}

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


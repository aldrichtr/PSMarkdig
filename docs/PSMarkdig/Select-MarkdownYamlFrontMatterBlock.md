---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-10-2026
PlatyPS schema version: 2024-05-01
title: Select-MarkdownYamlFrontMatterBlock
---

# Select-MarkdownYamlFrontMatterBlock

## SYNOPSIS

Return an object representing the Yaml Frontmatter of the given markdown document

## SYNTAX

### __AllParameterSets

```
Select-MarkdownYamlFrontMatterBlock [-Element] <Object>
```

## ALIASES

None

## DESCRIPTION

Accepts a [MarkdigDocument] wrapper or raw [MarkdownDocument] and returns the raw
Markdig.Extensions.Yaml.YamlFrontMatterBlock (a Markdig object).
Use ConvertFrom-MarkdownYamlFrontMatterBlock to convert it to a PowerShell object.

## EXAMPLES

## PARAMETERS

### -Element

The MarkdigDocument wrapper or raw MarkdownDocument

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

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: ConvertFrom-MarkdownTableRowBlock
---

# ConvertFrom-MarkdownTableRowBlock

## SYNOPSIS

Convert a table row into plain data describing its cell text.

## SYNTAX

### __AllParameterSets

```
ConvertFrom-MarkdownTableRowBlock [[-Row] <MarkdigElement>] [-NoLink] [-AsHashtable]
```

## ALIASES

None

## DESCRIPTION

Walks a TableRow's cells, converting each cell's inline content into plain text
the same way ConvertFrom-MarkdownTableBlock does (recreating markdown link syntax
unless -NoLink is given, recursing into any ContainerInline rather than reading
its Content property directly - see ConvertFrom-MarkdownListBlock's DESCRIPTION
for why).
Returns a [PSCustomObject] by default; -AsHashtable returns a
[hashtable] instead (see the "Return objects or hashtables" idiom).

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownTableRowBlock -Header | ConvertFrom-MarkdownTableRowBlock

### EXAMPLE 2

$doc | Select-MarkdownTableRowBlock -DataRow | ConvertFrom-MarkdownTableRowBlock -AsHashtable -NoLink

## PARAMETERS

### -AsHashtable

Return a hashtable instead of a PSCustomObject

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

### -NoLink

Return the link text only, without recreating markdown link syntax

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

### -Row

The TableRow (wrapped in a MarkdigElement, see ADR-0015) to convert

```yaml
Type: MarkdigElement
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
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

### MarkdigElement

{{ Fill in the Description }}

## OUTPUTS

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


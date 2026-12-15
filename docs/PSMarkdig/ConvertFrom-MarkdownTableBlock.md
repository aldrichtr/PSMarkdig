---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: ConvertFrom-MarkdownTableBlock
---

# ConvertFrom-MarkdownTableBlock

## SYNOPSIS

Convert a table block into plain data describing its headers, rows, and alignment.

## SYNTAX

### __AllParameterSets

```
ConvertFrom-MarkdownTableBlock [[-Table] <MarkdigElement>] [-NoLink] [-AsHashtable]
```

## ALIASES

None

## DESCRIPTION

Walks a Table's rows and cells, converting each cell's inline content into plain
text the same way ConvertFrom-MarkdownListBlock does (recreating markdown link
syntax unless -NoLink is given, recursing into any ContainerInline rather than
reading its Content property directly - see ConvertFrom-MarkdownListBlock's
DESCRIPTION for why).
Returns a [PSCustomObject] by default; -AsHashtable returns a
[hashtable] instead (see the "Return objects or hashtables" idiom).

Headers come from the first row (IsHeader = $true); every other row is returned
under Rows, each as an array of cell text in column order.
Alignment is read from
Table.ColumnDefinitions, one entry per column ('Left'/'Center'/'Right'/$null).

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownTableBlock | ConvertFrom-MarkdownTableBlock

### EXAMPLE 2

$doc | Select-MarkdownTableBlock | ConvertFrom-MarkdownTableBlock -AsHashtable -NoLink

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

### -Table

The Table (wrapped in a MarkdigElement, see ADR-0015) to convert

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


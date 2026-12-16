---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: ConvertFrom-MarkdownTableCellBlock
---

# ConvertFrom-MarkdownTableCellBlock

## SYNOPSIS

Convert a table cell into plain text (and its position/span metadata).

## SYNTAX

### __AllParameterSets

```
ConvertFrom-MarkdownTableCellBlock [[-Cell] <MarkdigElement>] [-NoLink] [-AsHashtable]
```

## ALIASES

None

## DESCRIPTION

Converts a TableCell's inline content into plain text the same way
ConvertFrom-MarkdownTableBlock/ConvertFrom-MarkdownTableRowBlock do (recreating
markdown link syntax unless -NoLink is given, recursing into any ContainerInline
rather than reading its Content property directly - see
ConvertFrom-MarkdownListBlock's DESCRIPTION for why).
Returns a [PSCustomObject]
by default; -AsHashtable returns a [hashtable] instead (see the "Return objects
or hashtables" idiom).

ColumnIndex is read directly from the cell (see Select-MarkdownTableCellBlock's
DESCRIPTION for how/when it gets computed - the parser itself always leaves it
-1); this function does not recompute it.

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownTableCellBlock -ColumnIndex 0 | ConvertFrom-MarkdownTableCellBlock

### EXAMPLE 2

$doc | Select-MarkdownTableCellBlock | ConvertFrom-MarkdownTableCellBlock -AsHashtable -NoLink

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

### -Cell

The TableCell (wrapped in a MarkdigElement, see ADR-0015) to convert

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


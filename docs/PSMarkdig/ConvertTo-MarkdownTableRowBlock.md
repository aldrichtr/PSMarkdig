---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: ConvertTo-MarkdownTableRowBlock
---

# ConvertTo-MarkdownTableRowBlock

## SYNOPSIS

Convert cell text into a detached table row block.

## SYNTAX

### __AllParameterSets

```
ConvertTo-MarkdownTableRowBlock [-Cells] <string[]> [-Header]
```

## ALIASES

None

## DESCRIPTION

Builds a new Markdig.Extensions.Tables.TableRow/TableCell directly from -Cells
(the same construction Add-MarkdownTableRowBlock uses - direct construction of
Table/TableRow/TableCell renders correctly, unlike ListBlock/ListItemBlock; see
the ADR for the table family) and returns it wrapped in a [MarkdigElement] (see
ADR-0015).
The returned row is not attached to any Table - use
Add-MarkdownTableRowBlock to insert it into one, or splice it into a Table's AST
directly.

## EXAMPLES

### EXAMPLE 1

$row = ConvertTo-MarkdownTableRowBlock -Cells 'Alice', '30'

### EXAMPLE 2

$row = ConvertTo-MarkdownTableRowBlock -Cells 'Name', 'Age' -Header

## PARAMETERS

### -Cells

The row's cell text, in column order

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Header

Mark the new row as a header row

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

## OUTPUTS

### MarkdigElement

{{ Fill in the Description }}

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


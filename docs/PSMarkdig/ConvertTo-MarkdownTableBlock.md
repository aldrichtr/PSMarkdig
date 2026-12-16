---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: ConvertTo-MarkdownTableBlock
---

# ConvertTo-MarkdownTableBlock

## SYNOPSIS

Convert header/row text into a detached table block.

## SYNTAX

### __AllParameterSets

```
ConvertTo-MarkdownTableBlock [-Headers] <string[]> [-Rows <string[][]>] [-Alignment <string[]>]
 [-Document <MarkdigDocument>]
```

## ALIASES

None

## DESCRIPTION

Builds markdown source text for the given headers/rows/alignment (the same way
Add-MarkdownTableBlock does, via New-MarkdownTableSource), parses it, and returns
the resulting detached Markdig.Extensions.Tables.Table wrapped in a
[MarkdigElement] (see ADR-0015).
The returned block is not attached to any
document - use Add-MarkdownTableBlock to insert it into one, or splice it into an
AST directly.

Direct construction of Table/TableRow/TableCell does render correctly (unlike
ListBlock/ListItemBlock - see the ADR for the table family), but this still
reparses generated source, for consistency with Add-/Set-MarkdownTableBlock and
because ColumnDefinitions/alignment is populated correctly for free by the parser.

## EXAMPLES

### EXAMPLE 1

$table = ConvertTo-MarkdownTableBlock -Headers 'Name', 'Age' -Rows @('Alice', '30'), @('Bob', '25')

### EXAMPLE 2

$table = ConvertTo-MarkdownTableBlock -Headers 'Name', 'Age' -Alignment 'Left', 'Right'

## PARAMETERS

### -Alignment

Per-column alignment, in column order.
Omitted columns default to no
explicit alignment

```yaml
Type: System.String[]
DefaultValue: '@()'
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

### -Document

An existing MarkdigDocument to use for the pipeline and context.
When omitted, a default pipeline is used.

```yaml
Type: MarkdigDocument
DefaultValue: ''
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

### -Headers

The header row's cell text, in column order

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

### -Rows

Each data row's cell text, in column order.
Pass one array per row:
-Rows @('a1', 'b1'), @('a2', 'b2')

```yaml
Type: System.String[][]
DefaultValue: '@()'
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


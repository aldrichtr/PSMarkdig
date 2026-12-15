---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: ConvertTo-MarkdownTableCellBlock
---

# ConvertTo-MarkdownTableCellBlock

## SYNOPSIS

Convert text into a detached table cell block.

## SYNTAX

### __AllParameterSets

```
ConvertTo-MarkdownTableCellBlock [-Text] <string> [-ColumnSpan <int>] [-RowSpan <int>]
```

## ALIASES

None

## DESCRIPTION

Builds a new Markdig.Extensions.Tables.TableCell directly from -Text (the same
construction Add-MarkdownTableCellBlock uses - direct construction of
Table/TableRow/TableCell renders correctly, unlike ListBlock/ListItemBlock; see
the ADR for the table family) and returns it wrapped in a [MarkdigElement] (see
ADR-0015).
The returned cell is not attached to any TableRow - use
Add-MarkdownTableCellBlock to insert it into one, or splice it into a TableRow's
AST directly.

## EXAMPLES

### EXAMPLE 1

$cell = ConvertTo-MarkdownTableCellBlock -Text 'Alice'

### EXAMPLE 2

$cell = ConvertTo-MarkdownTableCellBlock -Text 'Spans two columns' -ColumnSpan 2

## PARAMETERS

### -ColumnSpan

The new cell's column span

```yaml
Type: System.Int32
DefaultValue: 1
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

### -RowSpan

The new cell's row span

```yaml
Type: System.Int32
DefaultValue: 1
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

### -Text

The cell's text

```yaml
Type: System.String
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


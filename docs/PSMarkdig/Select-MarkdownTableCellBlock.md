---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: Select-MarkdownTableCellBlock
---

# Select-MarkdownTableCellBlock

## SYNOPSIS

Get table cell blocks from a parsed markdown document.

## SYNTAX

### __AllParameterSets

```
Select-MarkdownTableCellBlock [-Element] <Object> [-ColumnIndex <int>]
```

## ALIASES

Select-MarkdownTableCell

## DESCRIPTION

Returns Markdig.Extensions.Tables.TableCell elements from the AST, each wrapped in a
[MarkdigElement] (see ADR-0015).
Accepts a [MarkdigDocument] wrapper, a raw
[MarkdownObject], or a [MarkdigElement] (e.g.
a Table or TableRow from
Select-MarkdownTableBlock/Select-MarkdownTableRowBlock, to scope the search).

Markdig's pipe-table parser leaves every TableCell.ColumnIndex at its constructor
default of -1 (confirmed against Markdig 1.6.0 source/AST dumps) - it is never
populated during parsing.
This function computes it from the cell's position in its
row (Parent.IndexOf(cell)) and stamps it onto the cell before returning, so every
other function in this Group (and callers) can rely on ColumnIndex being correct.

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownTableCellBlock
# Returns every table cell in the document

### EXAMPLE 2

$doc | Select-MarkdownTableBlock | Select-MarkdownTableRowBlock -Header | Select-MarkdownTableCellBlock
# Returns only the header cells of the first table

## PARAMETERS

### -ColumnIndex

Only return cells at the given 0-based column index

```yaml
Type: System.Int32
DefaultValue: -1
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

### -Element

The MarkdigDocument wrapper, a MarkdigElement (e.g.
a Table/TableRow), or raw
MarkdownObject (document, a specific Table, or a specific TableRow) to search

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

### MarkdigElement

{{ Fill in the Description }}

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


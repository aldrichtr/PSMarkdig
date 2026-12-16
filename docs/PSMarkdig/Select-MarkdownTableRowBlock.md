---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: Select-MarkdownTableRowBlock
---

# Select-MarkdownTableRowBlock

## SYNOPSIS

Get table row blocks from a parsed markdown document.

## SYNTAX

### __AllParameterSets

```
Select-MarkdownTableRowBlock [-Element] <Object> [-Header] [-DataRow]
```

## ALIASES

Select-MarkdownTableRow

## DESCRIPTION

Returns Markdig.Extensions.Tables.TableRow elements from the AST, each wrapped in a
[MarkdigElement] (see ADR-0015).
Accepts a [MarkdigDocument] wrapper, a raw
[MarkdownObject], or a [MarkdigElement] (e.g.
a Table from Select-MarkdownTableBlock,
to scope the search to a single table).
Optionally filter to only the header row or
only data (non-header) rows.

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownTableRowBlock
# Returns every table row in the document

### EXAMPLE 2

$doc | Select-MarkdownTableBlock | Select-MarkdownTableRowBlock
# Returns only the rows belonging to the first table

### EXAMPLE 3

$doc | Select-MarkdownTableRowBlock -Header
# Returns only header rows

## PARAMETERS

### -DataRow

Only return data (non-header) rows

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

### -Element

The MarkdigDocument wrapper, a MarkdigElement (e.g.
a Table), or raw
MarkdownObject (document, or a specific Table) to search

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

### -Header

Only return the header row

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

### System.Object

{{ Fill in the Description }}

## OUTPUTS

### MarkdigElement

{{ Fill in the Description }}

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


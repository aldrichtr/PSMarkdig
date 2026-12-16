---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: Select-MarkdownTableBlock
---

# Select-MarkdownTableBlock

## SYNOPSIS

Return the table block(s) in a parsed markdown document.

## SYNTAX

### __AllParameterSets

```
Select-MarkdownTableBlock [-Element] <Object>
```

## ALIASES

Select-MarkdownTable

## DESCRIPTION

Accepts a [MarkdigDocument] wrapper or raw [MarkdownDocument] and returns each
Markdig.Extensions.Tables.Table element (the table container itself, not its individual
TableRow children - see Select-MarkdownTableRowBlock for that) wrapped in a
[MarkdigElement] (see ADR-0015).
Table is itself IEnumerable (ContainerBlock :
IList<Block>), so returning it directly would let PowerShell's pipeline unroll it
into its own rows; MarkdigElement prevents that for every caller, including one
that pipes a captured variable.

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownTableBlock
# Returns every table block in the document, each wrapped in a MarkdigElement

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

### MarkdigElement

{{ Fill in the Description }}

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


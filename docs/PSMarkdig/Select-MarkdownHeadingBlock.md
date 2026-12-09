---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-09-2026
PlatyPS schema version: 2024-05-01
title: Select-MarkdownHeadingBlock
---

# Select-MarkdownHeadingBlock

## SYNOPSIS

Get heading blocks from a parsed markdown document.

## SYNTAX

### __AllParameterSets

```
Select-MarkdownHeadingBlock [-Element] <Object> [-Level <int[]>]
```

## ALIASES

Select-MarkdownHeading

## DESCRIPTION

Returns HeadingBlock elements from the AST, optionally filtered by level.
Accepts a [MarkdigDocument] wrapper on the pipeline.

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownHeadingBlock
# Returns all headings

### EXAMPLE 2

$doc | Select-MarkdownHeadingBlock -Level 2
# Returns only H2 headings

### EXAMPLE 3

$doc | Select-MarkdownHeadingBlock -Level 1,2,3
# Returns H1, H2, and H3 headings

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

### -Level

Filter by heading level(s).
Valid values: 1-6.

```yaml
Type: System.Int32[]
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


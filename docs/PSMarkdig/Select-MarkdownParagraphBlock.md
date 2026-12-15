---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: Select-MarkdownParagraphBlock
---

# Select-MarkdownParagraphBlock

## SYNOPSIS

Get paragraph blocks from a parsed markdown document.

## SYNTAX

### __AllParameterSets

```
Select-MarkdownParagraphBlock [-Element] <Object>
```

## ALIASES

Select-MarkdownParagraph

## DESCRIPTION

Returns ParagraphBlock elements from the AST.
Accepts a [MarkdigDocument]
wrapper or raw [MarkdownDocument] on the pipeline.
ParagraphBlock is a
LeafBlock (not enumerable), so it is returned as the raw Markdig type,
matching Select-MarkdownHeadingBlock rather than the [MarkdigElement]
wrapper used for enumerable types like ListBlock/ListItemBlock.

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownParagraphBlock
# Returns all paragraphs in the document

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

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: ConvertTo-MarkdownParagraphBlock
---

# ConvertTo-MarkdownParagraphBlock

## SYNOPSIS

Convert text into a detached paragraph block.

## SYNTAX

### __AllParameterSets

```
ConvertTo-MarkdownParagraphBlock [-Text] <string> [-Document <MarkdigDocument>]
```

## ALIASES

None

## DESCRIPTION

Parses the given text as a paragraph and returns the resulting detached
Markdig.Syntax.ParagraphBlock.
The returned block is not attached to any
document - use Add-MarkdownParagraphBlock to insert it into one, or
splice it into an AST directly.

## EXAMPLES

### EXAMPLE 1

$paragraph = 'New paragraph text.' | ConvertTo-MarkdownParagraphBlock

## PARAMETERS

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

### -Text

The paragraph text

```yaml
Type: System.String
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

### Markdig.Syntax.ParagraphBlock

{{ Fill in the Description }}

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


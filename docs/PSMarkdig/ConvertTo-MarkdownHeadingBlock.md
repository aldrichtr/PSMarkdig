---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-10-2026
PlatyPS schema version: 2024-05-01
title: ConvertTo-MarkdownHeadingBlock
---

# ConvertTo-MarkdownHeadingBlock

## SYNOPSIS

Convert text into a detached heading block.

## SYNTAX

### __AllParameterSets

```
ConvertTo-MarkdownHeadingBlock [-Text] <string> [-Level <int>] [-Document <MarkdigDocument>]
```

## ALIASES

None

## DESCRIPTION

Builds an ATX heading from the given text and level, parses it, and returns the
resulting detached Markdig.Syntax.HeadingBlock.
The returned block is not attached
to any document - use Add-MarkdownHeadingBlock to insert it into one, or splice it
into an AST directly.

## EXAMPLES

### EXAMPLE 1

$heading = 'New Section' | ConvertTo-MarkdownHeadingBlock -Level 2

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

### -Level

The heading level (1-6)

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

The heading text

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

### Markdig.Syntax.HeadingBlock

{{ Fill in the Description }}

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-10-2026
PlatyPS schema version: 2024-05-01
title: ConvertTo-MarkdownFencedCodeBlock
---

# ConvertTo-MarkdownFencedCodeBlock

## SYNOPSIS

Convert code text into a detached fenced code block.

## SYNTAX

### __AllParameterSets

```
ConvertTo-MarkdownFencedCodeBlock [-Code] <string> [-Language <string>]
 [-Document <MarkdigDocument>]
```

## ALIASES

None

## DESCRIPTION

Builds a fenced code block from the given code and optional language, parses
it, and returns the resulting detached Markdig.Syntax.FencedCodeBlock.
The
returned block is not attached to any document - use
Add-MarkdownFencedCodeBlock to insert it into one, or splice it into an AST
directly.

## EXAMPLES

### EXAMPLE 1

$block = 'Get-Process' | ConvertTo-MarkdownFencedCodeBlock -Language powershell

## PARAMETERS

### -Code

The code content of the fenced code block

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

### -Language

The fence's info string (typically the language name)

```yaml
Type: System.String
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

### Markdig.Syntax.FencedCodeBlock

{{ Fill in the Description }}

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


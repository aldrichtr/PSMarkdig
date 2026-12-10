---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-09-2026
PlatyPS schema version: 2024-05-01
title: ConvertFrom-MarkdownFencedCodeBlock
---

# ConvertFrom-MarkdownFencedCodeBlock

## SYNOPSIS

Convert a fenced code block into its code content.

## SYNTAX

### __AllParameterSets

```
ConvertFrom-MarkdownFencedCodeBlock [[-FencedCodeBlock] <FencedCodeBlock>] [-AsObject]
```

## ALIASES

None

## DESCRIPTION

Returns the code content of a FencedCodeBlock as a plain string.
With
-AsObject, returns a [PSCustomObject] with Language and Code properties
instead, capturing both the fence's info string (language) and its code.

## EXAMPLES

### EXAMPLE 1

$codeBlock | ConvertFrom-MarkdownFencedCodeBlock

### EXAMPLE 2

$codeBlock | ConvertFrom-MarkdownFencedCodeBlock -AsObject

## PARAMETERS

### -AsObject

Return a [PSCustomObject] with Language and Code properties instead of a plain string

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

### -FencedCodeBlock

{{ Fill FencedCodeBlock Description }}

```yaml
Type: Markdig.Syntax.FencedCodeBlock
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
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

### Markdig.Syntax.FencedCodeBlock

{{ Fill in the Description }}

## OUTPUTS

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


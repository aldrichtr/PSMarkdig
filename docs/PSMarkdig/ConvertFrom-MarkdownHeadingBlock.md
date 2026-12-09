---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-09-2026
PlatyPS schema version: 2024-05-01
title: ConvertFrom-MarkdownHeadingBlock
---

# ConvertFrom-MarkdownHeadingBlock

## SYNOPSIS

Convert a heading block's inline content into plain text.

## SYNTAX

### __AllParameterSets

```
ConvertFrom-MarkdownHeadingBlock [[-Heading] <HeadingBlock>] [-NoLink]
```

## ALIASES

Format-HeadingText

## DESCRIPTION

Walks the HeadingBlock's inline content and concatenates it into a string.
If a
LinkInline is encountered, its markdown link syntax is recreated (`[text](url)`)
unless -NoLink is given, in which case only the link's text is kept.

## EXAMPLES

### EXAMPLE 1

$heading | ConvertFrom-MarkdownHeadingBlock

### EXAMPLE 2

$heading | ConvertFrom-MarkdownHeadingBlock -NoLink

## PARAMETERS

### -Heading

{{ Fill Heading Description }}

```yaml
Type: Markdig.Syntax.HeadingBlock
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

### -NoLink

Return the text only without link markup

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

### Markdig.Syntax.HeadingBlock

{{ Fill in the Description }}

## OUTPUTS

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


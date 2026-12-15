---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-10-2026
PlatyPS schema version: 2024-05-01
title: ConvertFrom-MarkdownListItemBlock
---

# ConvertFrom-MarkdownListItemBlock

## SYNOPSIS

Convert a list item block's inline content into plain text.

## SYNTAX

### __AllParameterSets

```
ConvertFrom-MarkdownListItemBlock [[-ListItem] <MarkdigElement>] [-NoLink]
```

## ALIASES

None

## DESCRIPTION

Walks the ListItemBlock's paragraph content and concatenates it into a
string.
If a LinkInline is encountered, its markdown link syntax is
recreated (`[text](url)`) unless -NoLink is given, in which case only
the link's text is kept.
A task-list checkbox is rendered as its
markdown source ("[ ] " or "[x] ") so the returned text reflects what
was actually written, matching Select-MarkdownListItemBlock's own
-Checked/-Unchecked filtering.

## EXAMPLES

### EXAMPLE 1

$item | ConvertFrom-MarkdownListItemBlock

### EXAMPLE 2

$item | ConvertFrom-MarkdownListItemBlock -NoLink

## PARAMETERS

### -ListItem

The ListItemBlock, wrapped in a MarkdigElement (see ADR-0015)

```yaml
Type: MarkdigElement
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

### MarkdigElement

{{ Fill in the Description }}

## OUTPUTS

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


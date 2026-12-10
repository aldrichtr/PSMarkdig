---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-10-2026
PlatyPS schema version: 2024-05-01
title: ConvertFrom-MarkdownListBlock
---

# ConvertFrom-MarkdownListBlock

## SYNOPSIS

Convert a list block into plain data describing its style and items.

## SYNTAX

### __AllParameterSets

```
ConvertFrom-MarkdownListBlock [[-List] <MarkdigElement>] [-NoLink] [-AsHashtable]
```

## ALIASES

None

## DESCRIPTION

Walks a ListBlock's style properties (IsOrdered, BulletType, OrderedStart,
OrderedDelimiter, IsLoose) and each ListItemBlock's inline content, converting the
inline content of each item into plain text the same way
ConvertFrom-MarkdownHeadingBlock does (recreating markdown link syntax unless
-NoLink is given).
Returns a [PSCustomObject] by default; -AsHashtable returns a
[hashtable] instead (see the "Return objects or hashtables" idiom).

Unlike ConvertFrom-MarkdownHeadingBlock's inline walker, this recurses into any
ContainerInline (e.g.
EmphasisInline for *italic*/**bold**) instead of reading its
Content property directly - PowerShell resolves an unrecognized Content access on a
ContainerInline by enumerating its children and collecting each child's own
Content, which happens to produce a plausible-looking string for a single level of
nesting but silently returns the children's un-joined values (stringified as
'System.Object[]') for anything nested two levels deep.

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownListBlock | ConvertFrom-MarkdownListBlock

### EXAMPLE 2

$doc | Select-MarkdownListBlock | ConvertFrom-MarkdownListBlock -AsHashtable -NoLink

## PARAMETERS

### -AsHashtable

Return a hashtable instead of a PSCustomObject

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

### -List

The ListBlock (wrapped in a MarkdigElement, see ADR-0015) to convert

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

Return the link text only, without recreating markdown link syntax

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


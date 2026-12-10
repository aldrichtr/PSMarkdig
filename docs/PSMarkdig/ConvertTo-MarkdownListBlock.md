---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-10-2026
PlatyPS schema version: 2024-05-01
title: ConvertTo-MarkdownListBlock
---

# ConvertTo-MarkdownListBlock

## SYNOPSIS

Convert item text into a detached list block.

## SYNTAX

### __AllParameterSets

```
ConvertTo-MarkdownListBlock [-Items] <string[]> [-Ordered] [-BulletType <char>] [-StartNumber <int>]
 [-OrderedDelimiter <char>] [-Loose] [-Document <MarkdigDocument>]
```

## ALIASES

None

## DESCRIPTION

Builds markdown source text for the given items (ordered or unordered, with the
given bullet/delimiter/start number/looseness), parses it, and returns the
resulting detached Markdig.Syntax.ListBlock wrapped in a [MarkdigElement] (see
ADR-0015).
The returned block is not attached to any document - use
Add-MarkdownListBlock to insert it into one, or splice it into an AST directly.
Mirrors ConvertTo-MarkdownHeadingBlock's detached-block pattern; direct
construction of ListBlock/ListItemBlock produces incorrectly rendered output, so
this reparses generated source the same way Add-MarkdownListBlock does.

## EXAMPLES

### EXAMPLE 1

$list = ConvertTo-MarkdownListBlock -Items 'First', 'Second', 'Third'

### EXAMPLE 2

$list = ConvertTo-MarkdownListBlock -Items 'First', 'Second' -Ordered -StartNumber 3

## PARAMETERS

### -BulletType

The bullet character for an unordered list

```yaml
Type: System.Char
DefaultValue: '-'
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

### -Items

The text of each list item, in order

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Loose

Create a loose list (blank line between items) instead of a tight one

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

### -Ordered

Create an ordered (numbered) list instead of an unordered (bulleted) list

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

### -OrderedDelimiter

The delimiter following the number in an ordered list

```yaml
Type: System.Char
DefaultValue: .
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

### -StartNumber

The starting number for an ordered list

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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

### MarkdigElement

{{ Fill in the Description }}

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


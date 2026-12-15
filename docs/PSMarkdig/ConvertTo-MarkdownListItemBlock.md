---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-10-2026
PlatyPS schema version: 2024-05-01
title: ConvertTo-MarkdownListItemBlock
---

# ConvertTo-MarkdownListItemBlock

## SYNOPSIS

Convert text into a detached list item block.

## SYNTAX

### __AllParameterSets

```
ConvertTo-MarkdownListItemBlock [-Text] <string> [-TaskList] [-Checked]
 [-Document <MarkdigDocument>]
```

## ALIASES

None

## DESCRIPTION

Builds a single-item unordered (or task) list from the given text,
parses it, and returns the resulting detached Markdig.Syntax.ListItemBlock.
The returned block is not attached to any document or list - use
Add-MarkdownListItemBlock to insert it into a ListBlock, or splice it
into an AST directly.

## EXAMPLES

### EXAMPLE 1

$item = 'New Item' | ConvertTo-MarkdownListItemBlock

### EXAMPLE 2

$item = 'Buy milk' | ConvertTo-MarkdownListItemBlock -TaskList -Checked

## PARAMETERS

### -Checked

Mark the task-list item as checked (implies -TaskList)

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

### -TaskList

Create a task-list item (adds a checkbox)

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

### -Text

The list item's text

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

### MarkdigElement

{{ Fill in the Description }}

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


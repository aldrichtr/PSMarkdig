---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: ConvertTo-MarkdownTaskList
---

# ConvertTo-MarkdownTaskList

## SYNOPSIS

Convert text into a detached task-list item block.

## SYNTAX

### __AllParameterSets

```
ConvertTo-MarkdownTaskList [-Text] <string> [-Checked] [-Document <MarkdigDocument>]
```

## ALIASES

None

## DESCRIPTION

A thin convenience wrapper over ConvertTo-MarkdownListItemBlock -TaskList (see
ADR-0016).
Builds a single-item task list from the given text, parses it, and
returns the resulting detached Markdig.Syntax.ListItemBlock with a checkbox
already present - ready to be inserted via Add-MarkdownListBlock/
Add-MarkdownListItemBlock/Add-MarkdownTaskList, or spliced into an AST directly.

## EXAMPLES

### EXAMPLE 1

$item = 'Buy milk' | ConvertTo-MarkdownTaskList

### EXAMPLE 2

$item = 'Buy milk' | ConvertTo-MarkdownTaskList -Checked

## PARAMETERS

### -Checked

Mark the task-list item as checked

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

### -Text

The task-list item's text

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


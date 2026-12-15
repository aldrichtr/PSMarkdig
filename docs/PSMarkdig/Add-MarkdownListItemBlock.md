---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-10-2026
PlatyPS schema version: 2024-05-01
title: Add-MarkdownListItemBlock
---

# Add-MarkdownListItemBlock

## SYNOPSIS

Add a new item to an existing list.

## SYNTAX

### __AllParameterSets

```
Add-MarkdownListItemBlock [-List] <MarkdigElement> -Text <string> [-Position <int>] [-TaskList]
 [-Checked] [-PassThru] [-WhatIf] [-Confirm]
```

## ALIASES

Add-MarkdownListItem

## DESCRIPTION

Creates a new ListItemBlock with the given text and inserts it into the
specified ListBlock at the given position.
Works for both unordered and
ordered lists (the new item's bullet/number is derived from the list and
its neighbor).
Optionally creates a task-list item with a checkbox.

Trivia (leading space, trailing line break) is set explicitly so the
RoundtripRenderer produces well-formed output.
Inserting into the middle
of an ordered list does not renumber the items that follow it - use
Update-MarkdownListItemBlock if sequential numbering matters.

Markdig has no Roundtrip renderer for Markdig.Extensions.TaskLists.TaskList,
so a task item's "[ ]"/"[x]" marker is not written back out by
Write-MarkdownElement (pre-existing Markdig limitation).
The Checked state
on the AST is still set correctly and can be read back by
Select-MarkdownListItemBlock/ConvertFrom-MarkdownListItemBlock.

## EXAMPLES

### EXAMPLE 1

$list | Add-MarkdownListItemBlock -Text 'New Item'
# Appends an item at the end of the list

### EXAMPLE 2

$list | Add-MarkdownListItemBlock -Text 'First' -Position 0
# Inserts an item at the very beginning of the list

### EXAMPLE 3

$list | Add-MarkdownListItemBlock -Text 'Buy milk' -TaskList -Checked
# Appends a checked task-list item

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

### -Confirm

Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- cf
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

The ListBlock to add the item to, wrapped in a MarkdigElement (see ADR-0015)

```yaml
Type: MarkdigElement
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

### -PassThru

Pass through the new ListItemBlock on the pipeline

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

### -Position

Position (0-based item index) to insert the new item.
-1 or omitting appends at the end.

```yaml
Type: System.Int32
DefaultValue: -1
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
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -WhatIf

Runs the command in a mode that only reports what would happen without performing the actions.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- wi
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

### MarkdigElement

{{ Fill in the Description }}

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


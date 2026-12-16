---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: ConvertFrom-MarkdownTaskList
---

# ConvertFrom-MarkdownTaskList

## SYNOPSIS

Convert a task-list item block into a structured object with its text and checked state.

## SYNTAX

### __AllParameterSets

```
ConvertFrom-MarkdownTaskList [[-TaskItem] <MarkdigElement>] [-NoLink]
```

## ALIASES

None

## DESCRIPTION

Walks a task-list item's paragraph content the same way
ConvertFrom-MarkdownListItemBlock does (recreating markdown link syntax unless
-NoLink is given), but instead of returning a flat string with "[x]"/"[ ]" baked
into the text, returns a [PSCustomObject] (PSTypeName 'PSMarkdig.TaskListItem')
with a real [bool] -Checked property and a -Text property that has the checkbox
marker stripped out - so callers get the checked state as $true/$false instead
of having to parse it back out of the text (see ADR-0016).

If the given item has no checkbox (it isn't actually a task-list item), -Checked
is returned as $null (rather than $false) to distinguish "not a task item" from
"an unchecked task item" - and a warning is written, consistent with
Remove-MarkdownTaskList's handling of the same "wrong kind of item" case.

## EXAMPLES

### EXAMPLE 1

$item | ConvertFrom-MarkdownTaskList
# @{ Text = 'Buy milk'; Checked = $false }

### EXAMPLE 2

$item | ConvertFrom-MarkdownTaskList -NoLink

## PARAMETERS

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

### -TaskItem

The task-list item, wrapped in a MarkdigElement (see ADR-0015)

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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### MarkdigElement

{{ Fill in the Description }}

## OUTPUTS

### System.Management.Automation.PSObject

{{ Fill in the Description }}

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


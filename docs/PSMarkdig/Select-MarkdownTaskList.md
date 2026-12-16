---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: Select-MarkdownTaskList
---

# Select-MarkdownTaskList

## SYNOPSIS

Get task-list items from a parsed markdown document.

## SYNTAX

### __AllParameterSets

```
Select-MarkdownTaskList [-Element] <Object> [-Checked] [-Unchecked]
```

## ALIASES

None

## DESCRIPTION

A thin convenience wrapper over Select-MarkdownListItemBlock -TaskList (see
ADR-0016).
A markdown task-list item ("- [ ] foo" / "- [x] foo") is not a distinct
Markdig AST node type - it's a plain Markdig.Syntax.ListItemBlock whose paragraph
inline content happens to contain a Markdig.Extensions.TaskLists.TaskList checkbox.
This function hides that detail so callers never pass -TaskList themselves.
Returns
the same [MarkdigElement]-wrapped ListItemBlocks as Select-MarkdownListItemBlock,
always filtered to only task-list items.

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownTaskList
# Returns every task-list item in the document

### EXAMPLE 2

$doc | Select-MarkdownListBlock | Select-MarkdownTaskList
# Returns only the task-list items belonging to the first list

### EXAMPLE 3

$doc | Select-MarkdownTaskList -Checked
# Returns only the checked task-list items

## PARAMETERS

### -Checked

Only return task-list items that are checked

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

### -Element

The MarkdigDocument wrapper, a MarkdigElement (e.g.
a ListBlock), or raw
MarkdownObject (document, or a specific ListBlock) to search

```yaml
Type: System.Object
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

### -Unchecked

Only return task-list items that are unchecked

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

### System.Object

{{ Fill in the Description }}

## OUTPUTS

### MarkdigElement

{{ Fill in the Description }}

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


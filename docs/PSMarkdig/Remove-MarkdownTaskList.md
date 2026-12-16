---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: Remove-MarkdownTaskList
---

# Remove-MarkdownTaskList

## SYNOPSIS

Remove a task-list item from the document AST.

## SYNTAX

### __AllParameterSets

```
Remove-MarkdownTaskList [-TaskItem] <MarkdigElement> -Document <MarkdigDocument> [-WhatIf]
 [-Confirm]
```

## ALIASES

None

## DESCRIPTION

A thin convenience wrapper over Remove-MarkdownListItemBlock (see ADR-0016).
A
markdown task-list item is a plain Markdig.Syntax.ListItemBlock with a checkbox
inline, so removal is identical to removing any other list item - this function
exists purely to let callers speak in task-list vocabulary (-TaskItem) instead of
-ListItem.

If the given item has no checkbox (it isn't actually a task-list item),
a warning is written and the item is still removed - consistent with this
project's existing "wrong kind of item" handling (see
Update-MarkdownListItemBlock's -Checked/-Unchecked no-op on a plain item), but
escalated to Write-Warning rather than Write-Debug here because removal, unlike a
no-op flag, is destructive and the caller likely has the wrong item in hand.

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownTaskList -Checked | Remove-MarkdownTaskList -Document $doc
# Remove all checked task-list items from the document

## PARAMETERS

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

### -Document

The MarkdigDocument that contains this task-list item (needed to mark dirty)

```yaml
Type: MarkdigDocument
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

### -TaskItem

The task-list item to remove, wrapped in a MarkdigElement (see ADR-0015)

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

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}


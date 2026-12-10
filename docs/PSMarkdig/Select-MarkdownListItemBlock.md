---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-10-2026
PlatyPS schema version: 2024-05-01
title: Select-MarkdownListItemBlock
---

# Select-MarkdownListItemBlock

## SYNOPSIS

Get list item blocks from a parsed markdown document.

## SYNTAX

### __AllParameterSets

```
Select-MarkdownListItemBlock [-Element] <Object> [-TaskList] [-Checked] [-Unchecked]
```

## ALIASES

Select-MarkdownListItem

## DESCRIPTION

Returns ListItemBlock elements from the AST, each wrapped in a [MarkdigElement]
(see ADR-0015).
Accepts a [MarkdigDocument] wrapper, a raw [MarkdownObject], or a
[MarkdigElement] (e.g.
a ListBlock from Select-MarkdownListBlock, to scope the
search to a single list).
Optionally filter to only task-list items (those with a
checkbox) and by their Checked state.

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownListItemBlock
# Returns every list item in the document

### EXAMPLE 2

$doc | Select-MarkdownListBlock | Select-MarkdownListItemBlock
# Returns only the items belonging to the first list

### EXAMPLE 3

$doc | Select-MarkdownListItemBlock -TaskList -Checked
# Returns only the checked task-list items

## PARAMETERS

### -Checked

Only return task-list items that are checked (implies -TaskList)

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

### -TaskList

Only return items that are task-list items (have a checkbox)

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

### -Unchecked

Only return task-list items that are unchecked (implies -TaskList)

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

